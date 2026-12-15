{ writeShellApplication, nodejs_24, ffmpeg }:
writeShellApplication {
  name = "local-audio-mcp";
  runtimeInputs = [ nodejs_24 ffmpeg ];
  text = ''
    exec node ${./server.mjs}
  '';
}
