"""Immutable installed artifact and input metadata for the timing campaign."""
import json
import socket
from hashlib import sha256
from pathlib import Path
from evidence import ROOT, LAB, rows, sha
from run_study import installed
from v41_protocol import plan


def snapshot():
    tasks=[dict(label=job["label"],suite=part["suite"]) for job in plan("study_v41") for part in job["segments"]]
    inputs={}
    for line in rows(ROOT/"raw/inputs/inputs.sha256"):
        digest,name=line.split()
        s=(LAB/name).stat()
        inputs[name]=[digest,s.st_size,s.st_mtime_ns,s.st_ctime_ns]
    return dict(installation=installed(tasks),inputs=inputs,activation=sha("/data/hbg/activate.sh"),
                machine=sha256(socket.gethostname().encode()).hexdigest(),
                probe=sha(LAB/"build/alloc_watch.so"))


if __name__=="__main__":
    print(json.dumps(snapshot(),indent=2,sort_keys=True))
