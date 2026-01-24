import grpc
import time
from service import service_pb2
from service import service_pb2_grpc

def run():
    # 1. Create a channel to the server
    # 'localhost:50051' matches the port set in your server.py
    with grpc.insecure_channel('localhost:50051') as channel:
        
        # 2. Create the Stub
        stub = service_pb2_grpc.TrebleServiceStub(channel)

        # # --- Example A: Unary Call ---
        # print("--- Testing Unary RPC ---")
        # request = service_pb2.ConnectRequest()
        # response = stub.SayHello(request)
        # print(f"Greeter client received: {response.message}")

        # --- Example B: Server Streaming Call ---
        print("\n--- Testing Server Streaming RPC ---")
        stream_request = service_pb2.ConnectRequest()
        responses = stub.StreamScores(stream_request)
        
        # The response is an iterable (generator)
        for r in responses:
            print(f"Stream response: {r}")

if __name__ == "__main__":
    run()