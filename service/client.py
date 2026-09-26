import sys
import os

# Add both repository root and service dir to sys.path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import grpc
import time
try:
    from service import service_pb2, service_pb2_grpc
except ImportError:
    import service_pb2, service_pb2_grpc
import numpy as np


positions = {
    "outside1to20": np.array([935, 594]),
    "outside20to5": np.array([991, 516]),
    "outside5to12": np.array([1000, 434]),
    "outside12to9": np.array([976, 360]),
    "outside9to14": np.array([927, 300]),
    "outside14to11": np.array([868, 252]),
    "outside11to8": np.array([799, 220]),
    "outside8to16": np.array([726, 199]),
    "outside16to7": np.array([650, 190]),
    "outside7to19": np.array([574, 194]),
    "outside19to3": np.array([501, 211]),
    "outside3to17": np.array([433, 240]),
    "outside17to2": np.array([374, 285]),
    "outside2to15": np.array([332, 347]),
    "outside15to10": np.array([318, 425]),
    "outside10to6": np.array([345, 511]),
    "outside6to13": np.array([422, 594]),
    "outside13to4": np.array([544, 655]),
    "outside4to18": np.array([692, 677]),
    "outside18to1": np.array([832, 650]),
}
positions4 = {
    "outside1to20": np.array([853, 184]),
    "outside20to5": np.array([788, 158]),
    "outside5to12": np.array([718, 142]),
    "outside12to9": np.array([648, 133]),
    "outside9to14": np.array([576, 134]),
    "outside14to11": np.array([508, 144]),
    "outside11to8": np.array([445, 162]),
    "outside8to16": np.array([391, 193]),
}
positions2 = {
    "outside1to20": np.array([316, 466]),
    "outside20to5": np.array([383, 535]),
    "outside5to12": np.array([495, 582]),
    "outside12to9": np.array([639, 591]),
    "outside9to14": np.array([784, 556]),
    "outside14to11": np.array([904, 485]),
    "outside11to8": np.array([976, 396]),
    "outside8to16": np.array([998, 306]),
    "outside16to7": np.array([979, 229]),
}
positions0 = {
    "outside1to20": np.array([477, 143]),
    "outside20to5": np.array([416, 169]),
    "outside5to12": np.array([361, 205]),
    "outside12to9": np.array([323, 249]),
    "outside9to14": np.array([309, 297]),
    "outside14to11": np.array([327, 349]),
    "outside11to8": np.array([385, 398]),
    "outside8to16": np.array([488, 428]),
    "outside16to7": np.array([617, 435]),
}


def run():
    # 1. Create a channel to the server
    # 'localhost:50051' matches the port set in your server.py
    with grpc.insecure_channel("192.168.178.70:50051") as channel:

        # 2. Create the Stub
        stub = service_pb2_grpc.TrebleServiceStub(channel)

        # # --- Example A: Unary Call ---
        # print("--- Testing Unary RPC ---")
        # request = service_pb2.ConnectRequest()
        # response = stub.SayHello(request)
        # print(f"Greeter client received: {response.message}")

        # --- Example B: Server Streaming Call ---
        print("\n--- Testing Server Streaming RPC ---")
        print(stub.GetBoardConfig(service_pb2.GetBoardConfigMessage()))
        #print(
        #    stub.SetBoardConfig(
        #        service_pb2.BoardConfig(
        #            camera_configs=[
        #                service_pb2.CameraConfig(
        #                    cam_id=6,
        #                    corners=[
        #                        service_pb2.Corner(
        #                            name=name,
        #                            image_coord=service_pb2.Coordinate(x=p[0], y=p[1]),
        #                        )
        #                        for name, p in positions.items()
        #                    ],
        #                )
        #            ]
        #        )
        #    )
        #)
        stream_request = service_pb2.StreamCvDebugRequest()
        responses = stub.StreamCvDebug(stream_request)

        # The response is an iterable (generator)
        for r in responses:
            print(f"Stream response: {r}")


def main():
    run()


if __name__ == "__main__":
    main()

