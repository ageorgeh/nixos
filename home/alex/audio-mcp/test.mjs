import { execFileSync } from "node:child_process";
import assert from "node:assert/strict";
import { fileURLToPath } from "node:url";
import { mkdirSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
const home = mkdtempSync(tmpdir() + "/audio-mcp-");
try {
  mkdirSync(home + "/Videos");
  const path = home + "/Videos/stereo test.wav",
    vid = home + "/Videos/video.mp4";
  const gen = (...args) =>
    execFileSync("ffmpeg", ["-nostdin", "-v", "error", ...args]);
  gen(
    "-f",
    "lavfi",
    "-i",
    "aevalsrc=sin(440*2*PI*t)*0.5|sin(330*2*PI*t)*0.3:s=48000:d=31",
    "-c:a",
    "pcm_s16le",
    path,
  );
  gen(
    "-f",
    "lavfi",
    "-i",
    "color=size=32x32:rate=1:duration=5",
    "-i",
    path,
    "-t",
    "5",
    "-c:v",
    "mpeg4",
    "-c:a",
    "aac",
    vid,
  );
  const clips = [
    { path },
    { path, start: 7, end: 12 },
    {
      path: vid,
      start: 3,
      end: 4,
      channel: "right",
      compare: { path, start: 1, end: 2, channel: "left" },
    },
    { path, end: 31 },
    { path: "/etc/hosts" },
    { path, start: 120 },
    { path, end: 30 },
  ];
  const requests = [
    { method: "initialize", params: { protocolVersion: "2025-06-18" } },
    { method: "tools/list" },
    ...clips.map((args, i) => ({
      method: "tools/call",
      params: { name: i ? "audio_listen" : "audio_metadata", arguments: args },
    })),
  ];
  const res = execFileSync(
    process.argv[2] || process.execPath,
    process.argv[2]
      ? []
      : [fileURLToPath(new URL("./server.mjs", import.meta.url))],
    {
      env: { ...process.env, HOME: home },
      input:
        requests
          .map((r, id) => JSON.stringify({ id, jsonrpc: "2.0", ...r }))
          .join("\n") + "\n",
      maxBuffer: 24e6,
      encoding: "utf8",
    },
  )
    .trim()
    .split("\n")
    .map((r) => JSON.parse(r).result);
  assert.equal(res[1].tools.length, 2);
  assert.equal(JSON.parse(res[2].content[0].text).streams[0].channels, 2);
  const wav = (r) => {
    assert(!r.isError, r.content[0].text);
    return Buffer.from(r.content[1].data, "base64");
  };
  const five = wav(res[3]);
  assert.equal(five.length, 960044);
  assert.equal(res[3].content[1].data.length, 1280060);
  const expected = execFileSync("ffmpeg", [
    "-v",
    "error",
    "-i",
    path,
    "-ss",
    "7",
    "-t",
    "5",
    "-f",
    "s16le",
    "-",
  ]);
  assert(five.subarray(44).equals(expected));
  assert.equal(wav(res[4]).length, 96044);
  assert.equal(res[4].content.length, 4);
  for (let i = 5; i <= 7; i++) assert(res[i].isError);
  assert.equal(wav(res[8]).length, 5760044);
  console.log(
    "PASS 5s and 30s PCM, exact samples, metadata, video, left/right, pairing and bounds",
  );
} finally {
  rmSync(home, { recursive: true, force: true });
}
