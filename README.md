# GTA IV PS5 port: fast installer for firmware 14.42

An unofficial rebuild of the installer payload from [elripalda/gta4-ps5](https://github.com/elripalda/gta4-ps5) v1.5. The source is unchanged; it is built with a newer payload SDK that knows firmware 14.42.

**No game files are included.** You need the port, your own USA disc image and Title Update 8.

## The problem

On 14.42 the payload shipped in v1.5 doesn't start. After 15 seconds the port falls back to its in-app installer, which is much slower.

| PS5 CFI-1016A, 14.42, internal storage | Shipped v1.5 | This rebuild |
|---|---|---|
| Payload starts | No | Yes, after 0.5 s |
| Copy speed | Fell from 145 to 2 MB/s | 199 MB/s average |
| Result | 15% after 97 s, then I stopped it | Installed in 46 s |

Tested on one console only.

## Use

1. Close GTA IV.
2. In `/data/homebrew/PPSA94004/payloads/`, rename `gta4-ps5-installer.elf` to `gta4-ps5-installer.elf.orig`.
3. Copy the `gta4-ps5-installer.elf` from this repository there.
4. With your payload loader listening on port 9021, open GTA IV from the PS5 home screen and install.

To undo it, delete the new file and rename the old one back. If the port releases a version that supports your firmware, use that instead.

SHA-256: `0d296fc0df107d2a64bdaad06dc4d3bdbb3c3028fddeddfdd85ed607df4e401c`

## Not fixed

- Crashes in the game itself. I had one right after the first launch (CE-108255-1); the second launch ran.
- PS5 trophies. On my console the port logs "The relay didn't answer". That payload is not rebuilt here.

## Build

`build.sh` downloads pinned sources and produces the same file, byte for byte, with LLVM 18 on macOS:

```bash
brew install llvm@18
LLVM_CONFIG=/opt/homebrew/opt/llvm@18/bin/llvm-config ./build.sh
```

- Port: `85fb601`
- SDK: release v0.50, with startup code from [`dfcd88c`](https://github.com/ps5-payload-dev/sdk/commit/dfcd88c5b30c6afd60a8ee771e46fef23e6a6aa0) ("Added 14.42 Support")
- zlib 1.3.1

## Credits and license

The installer is by elripalda and the gta4-ps5 contributors. 14.42 support is by EchoStretch, in the ps5-payload-dev SDK. GPL-3.0, like the port.
