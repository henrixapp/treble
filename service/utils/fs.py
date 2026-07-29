import numpy as np
import os
import pathlib
import json
from google.protobuf.json_format import MessageToJson, Parse


def load_file_np(fname):
    if os.path.isfile(fname):
        return np.load(fname)
    return None


def save_file_np(fname, arr):
    pathlib.Path(os.path.basename(fname)).mkdir(parents=True, exist_ok=True)
    np.save(fname, arr)


def load_file_json(fname):
    if os.path.isfile(fname):
        return json.load(open(fname))
    return None


def save_file_json(fname, arr):
    pathlib.Path(os.path.basename(fname)).mkdir(parents=True, exist_ok=True)
    open(fname, "w").write(MessageToJson(arr))
