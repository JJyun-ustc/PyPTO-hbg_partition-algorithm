"""Parallelism only across independent offline logs. Join in original tag order."""
from concurrent.futures import ProcessPoolExecutor
from collections import defaultdict
from functools import lru_cache
import os

@lru_cache(maxsize=1)
def graphs():
    from definition import load
    return load()

def ordered(fn,tags):
    n=int(os.environ.get('V3_TRACE_WORKERS','4'))
    assert 1<=n<=12
    if n==1 or len(tags)<2:
        yield from map(fn,tags)
    else:
        with ProcessPoolExecutor(max_workers=min(n,len(tags))) as workers:
            yield from workers.map(fn,tags,chunksize=1)

def collect(fn,tags):
    out=defaultdict(list)
    for block in ordered(fn,tags):
        for name,rows in block.items():out[name].extend(rows)
    return out
