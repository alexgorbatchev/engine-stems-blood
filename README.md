# engine-stems-blood

Read the MP4 container metadata of an Engine DJ stem file from a Blood program. `engine_stems_blood.inspect(bytes)` returns box offsets and sizes, sample and chunk counts, and a hint about the AAC sample format. Callers supply the bytes. The library performs no file or process operations.

`SampleFormat.EngineStereo` means the sampled AAC data has the expected Engine stereo marker. Ordinary multichannel AAC can return `Unrecognized`; the hint alone cannot establish whether the audio is encrypted. The channel count and sample rate describe the Engine stem convention.

The implementation derives its metadata layout and sample hint from [engine-stem-cli](https://github.com/alexgorbatchev/engine-stem-cli).

Install Blood 0.0.26, then run `just check` to type-check, lint, and run the tests. The fixtures construct their container metadata and sample bytes in memory.

[MIT License](LICENSE)
