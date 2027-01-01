"""Independently generate every selected Graph and Flat tensor plus the PyTorch oracle."""
import os
import sys
from pathlib import Path

import torch
from evidence import ROOT, csvin, csvout, insist
from fast_protocol import REPRESENTATIVE, SHORT
from operator_bytes import identity
from operators import materialize, scene


def generate(order, wrapped):
    for suite,shape in order:
        owner,_=scene(suite, wrapped)
        inputs,oracle,_=materialize(owner(),suite,shape)
        left,right=identity(inputs,oracle,suite)
        yield dict(suite=suite,shape=shape,inputs=left,golden=right)
        del inputs,oracle


if __name__ == "__main__":
    torch.set_num_threads(4)
    pairs=[("attention",x) for x in SHORT["attention_graph"]]+[("bgemm",x) for x in REPRESENTATIVE]
    graph=list(generate(pairs,True))
    flat=list(generate(pairs[::-1],False))[::-1]
    insist(graph==flat,"mismatched generated materials")
    old={(r["suite"],r["shape"]):r for r in csvin(ROOT/"raw/operators/graph.csv")}
    for r in graph:
        key=r["suite"],r["shape"]
        if key in old:insist(old[key]==r,"modified oracle",key)
    csvout(ROOT/"raw/operators/short.csv",graph)
    print(len(graph),"independent input and oracle pairs in both directions agree")
