#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mp=${MICROPYTHON:?set MICROPYTHON to your Unix executable with kanti built in}
tmp=$(mktemp -d "${TMPDIR:?}/kanti-mp.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
cp -R test "$tmp/"
cp test/check.py "$tmp/"
cd "$tmp"
"$mp" check.py > counts
python3 - <<'PY'
import struct
counts = list(map(int,open("counts")))
rows = [list(map(int,l.split())) for l in open('test/expected.txt')]
assert len(counts)==len(rows)==50
with open("pcm.bin","rb") as f:
    for got,(i,n,want) in zip(counts,rows):
        assert got==n,(i,got,n)
        data=f.read(2*n)
        assert len(data)==2*n
        h=2166136261
        for b in data: h=((h^b)*16777619)&0xffffffff
        assert h==want,(i,h,want)
    assert not f.read(1)
print("MicroPython 50/50, %d samples, 0 failures"%sum(counts))
PY
