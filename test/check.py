import kanti

def fail(pcm):
    raise ValueError("callback")

for text, fun in [("", len), ("hi", fail)]:
    try:
        kanti.stream(text, fun)
        raise AssertionError()
    except ValueError:
        pass
out = open("pcm.bin", "wb")
with open("test/sentences.txt") as f:
    for line in f:
        n = kanti.stream(line.strip(), out.write)
        print(n)
out.close()
assert kanti.sample_rate == 24000
assert kanti.say("Hello.", 42) != kanti.say("Hello.")
