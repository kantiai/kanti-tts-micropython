# Kanti TTS for MicroPython

**A small English voice that speaks offline.** Text to speech (TTS) as a MicroPython module, with the voice inside the firmware. No cloud, no Wi-Fi and no API key.

[![Type a sentence and hear it made in your browser](https://raw.githubusercontent.com/kantiai/kanti-tts/main/assets/card.png)](https://kantiai.com/?utm_source=micropython&utm_medium=listing)

[Hear it at kantiai.com](https://kantiai.com/?utm_source=micropython&utm_medium=listing) · [All toolkits](https://github.com/kantiai/kanti-sdk) · [A voice of your own](https://kantiai.com/for-products/)

```python
import kanti
with open("hello.pcm", "wb") as f:
    n = kanti.stream("Hello.", f.write)
print(n, kanti.sample_rate)
```

## Put it on a board

[Download a ready-made firmware](https://github.com/kantiai/kanti-tts-micropython/releases/latest) with MicroPython 1.30.0 and the voice inside. This replaces the firmware on your board.

| Board | File | How |
|---|---|---|
| Raspberry Pi Pico 2 | `...RPI_PICO2.uf2` | Hold BOOTSEL, plug it in, copy the file to the drive |
| ESP32-S3, 4 MB flash or more | `...ESP32_S3.bin` | `esptool --chip esp32s3 write-flash 0 FILE` |
| ESP32-C3, 4 MB flash or more | `...ESP32_C3.bin` | `esptool --chip esp32c3 write-flash 0 FILE` |

On the two ESP32 boards the voice takes about 525 KB of the firmware, because a memory-saving build leaves the RAM to MicroPython.

The 50 sentence test below runs on a computer. These board files are built by GitHub and were not run on a real board yet. If one fails for you, please [open an issue](https://github.com/kantiai/kanti-tts-micropython/issues).

## Build it into your firmware

The module is C, so it is built into MicroPython as a user C module. From the MicroPython 1.30 source tree, with this repository at `$KANTI`:

```sh
# Raspberry Pi Pico 2
make -C ports/rp2 BOARD=RPI_PICO2 USER_C_MODULES="$KANTI/micropython.cmake"
# ESP32-S3 (use KANTI_ESP32_C3 for the C3)
make -C ports/esp32 BOARD_DIR="$KANTI/boards/KANTI_ESP32_S3" USER_C_MODULES="$KANTI/micropython.cmake"
```

The two ESP32 board files make the app partition 2.4 MB, because MicroPython with the voice is a little larger than the usual 1.9 MB. MicroPython puts its files in the space that is left.

[The build file](.github/workflows/firmware.yml) in this repository has every command.

## Use it

- `kanti.stream(text, callback[, seed])` calls the callback with `bytes` of signed 16-bit mono sound and returns the number of samples.
- `kanti.say(text[, seed])` returns all the bytes together. Allow 48 KB for every second.
- `kanti.sample_rate` is `24000`. The default seed is `0x5EED1234`.
- Empty text raises `ValueError`. A second call while the voice is busy raises `RuntimeError`.

The calls wait until the speech is made, so run them in a worker in an interactive program. To hear it, write the samples to an I2S amplifier such as the MAX98357A.

## Test

The test speaks 50 sentences with MicroPython's Unix port and compares every sample.

```sh
make -C ports/unix PROG=kanti-python USER_C_MODULES="$(dirname "$KANTI")"
MICROPYTHON=/path/to/kanti-python test/check.sh
```

## Licence

Apache-2.0 for the code and the voice. Keep [NOTICE](NOTICE) and [CMUDICT-LICENSE](CMUDICT-LICENSE) with it.
