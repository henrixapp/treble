import logging
from concurrent import futures
from service import service_pb2, service_pb2_grpc
import grpc
import time
import threading
from queue import Queue
logger = logging.getLogger("server")
class OneInputQueue:
    def __init__(self):
        self.queues = []
    def register(self):
        self.queues +=[Queue()]
        return self.queues[-1]
    def put(self,message):
        for i in self.queues:
            i.put(message)
queue = OneInputQueue()        
class TrebleServer(service_pb2_grpc.TrebleService):
    def GetBoardConfig(self,request,context):
        return service_pb2.BoardConfig(corners=[])
    def StreamScores(self,request,context):
        q = queue.register()
        while True:
            item = q.get()
            yield item
            time.sleep(0.1)
    
def serve():
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=10))
    service_pb2_grpc.add_TrebleServiceServicer_to_server(TrebleServer(), server)
    server.add_insecure_port("[::]:50051")
    server.start()
    server.wait_for_termination()

if __name__ == "__main__":
    server_thread = threading.Thread(target=serve, daemon=True)
    server_thread.start()
    while True:
        res = input("Score:")
        mult = input("Multi:")
        score = service_pb2.SingleDartScore(field=int(res),multiplicity=int(mult))
        queue.put(score)