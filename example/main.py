import kanti

with open("hello.pcm", "wb") as file:
    n = kanti.stream("Hello, I am Kanti.", file.write)
print(n, "samples at", kanti.sample_rate, "Hz")
