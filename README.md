# engine-stems-blood

Inspect, decrypt, and encrypt Engine DJ stem files from a Blood program. Callers supply the bytes of each file. The library performs no file or process operations.

`engine_stems_blood.inspect(bytes)` returns box offsets and sizes, sample and chunk counts, and an `Encryption` status for the first track. The channel count and sample rate describe the Engine stem convention.

## Encryption status

Engine DJ encrypts every sample on its own with AES-128-ECB and PKCS#7 padding, so an encrypted track lists a size for each sample and every size is a multiple of 16.

- `Clear` means at least one sample is not whole AES blocks. Decryption refuses such a track.
- `Encrypted` means every listed size is whole blocks.
- `Undetermined` means the track has fewer than two samples, has one constant whole-block size, which uncompressed audio can also have, or has fewer than eight samples that start like clear Engine audio.

The status does not depend on a key. Only decryption shows whether a key fits.

## Decrypt and encrypt

```blood
let cipher = engine_stems_blood.Cipher.from_engine_binary(binary)?
let layout = engine_stems_blood.read_layout(data)?
let decrypted = layout.decrypt<Stopped>(data, cipher) { => check_for_cancellation()? }?
let encrypted = layout.encrypt<Stopped>(data, cipher) { => check_for_cancellation()? }?
```

Each call takes the layout that was read from the same bytes.

`Cipher.from_engine_binary` reads the key from the contents of an Engine DJ macOS binary, thin or universal. It decodes the ARM64 initializer that builds the key and never executes it. Unknown, incomplete, and ambiguous initializer layouts fail with `UnsupportedBinary`. The package contains no key, and a `Cipher` cannot be read back or printed. The supported layout was verified against Engine DJ Desktop 5.1.0.

`read_layout` validates every sample table and refuses fragmented files and boxes that store their own file offsets. `Layout.decrypt` and `Layout.encrypt` rewrite the first track and return a container with updated sample sizes and chunk offsets. Other tracks and unrelated boxes are preserved. `encrypt` does not check whether the input is already encrypted. The closure runs before each sample, and its failure stops the work.

AES-128-ECB is implemented here because Blood 0.0.28 provides only AES-GCM. The tests check it against the FIPS-197 and NIST SP 800-38A vectors. The implementation is not constant-time and is meant for local files.

The container and key layouts derive from [engine-stem-cli](https://github.com/alexgorbatchev/engine-stem-cli).

## Develop

Install Blood 0.0.28, then run `just check` to type-check, lint, and run the tests. The tests build their containers and Mach-O files in memory with a made-up key.

[MIT License](LICENSE)
