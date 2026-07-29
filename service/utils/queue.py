from queue import Queue
class OneInputQueue:
    def __init__(self):
        self.queues = {}
    def register(self,name):
        self.queues[name]= Queue()
        return self.queues[name]
    def put(self,message):
        for s,i in self.queues.items():
            i.put(message)
    def remove(self,name):
        print("Freeing ",name)
        del self.queues[name]