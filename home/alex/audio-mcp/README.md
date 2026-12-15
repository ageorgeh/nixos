# Local audio for Codex

Home Manager supplies `local-audio-mcp` on Linux. The Linux Codex config registers the command as
`local_audio`. It runs over stdio, uses Node.js and FFmpeg from the Nix package and needs no API key.
Start a new Codex session after changing the registration.

From the NixOS configuration root, build and exercise the packaged command without switching the system.

```sh
rtk nix build --out-link /tmp/audio-mcp-check .#local-audio-mcp
rtk node home/alex/audio-mcp/test.mjs /tmp/audio-mcp-check/bin/local-audio-mcp
```

The check makes temporary stereo and video fixtures. It compares PCM samples across a five-second window
and tests longer audio, two clips, channel selection and invalid requests. For an end-to-end check call
`audio_listen` in Codex on a known recording. Verify that you hear an event late in the clip.

The two tools accept absolute media paths in Videos, Music or code under the current home directory.
`audio_metadata` returns stream details. `audio_listen` returns an unnormalised 16-bit PCM WAV plus the actual
time range. Use `start` and `end` in seconds and optional `channel`, `stream` or a second clip in `compare`.
The default is up to 20 seconds with a maximum of 30 seconds combined. Audio returned to Codex becomes
model input. Only request material appropriate to the conversation.
