import { execFileSync } from "node:child_process";
import { realpathSync, statSync } from "node:fs";
import { isAbsolute, extname } from "node:path";
import { createInterface } from "node:readline";
import { homedir } from "node:os";

const path = {
  type: "string",
  description:
    "Absolute path to local audio or video under ~/Videos, ~/Music or ~/code.",
};
const clip = {
  type: "object",
  additionalProperties: false,
  required: ["path"],
  properties: {
    path,
    start: {
      type: "number",
      minimum: 0,
      description: "Seconds from start of file, default 0.",
    },
    end: {
      type: "number",
      exclusiveMinimum: 0,
      description: "Exclusive end in seconds, default up to 20 seconds later.",
    },
    channel: { enum: ["stereo", "mono", "left", "right"], type: "string" },
    stream: {
      type: "integer",
      minimum: 0,
      description: "Zero-based audio stream index.",
    },
  },
};
const tools = [
  {
    name: "audio_metadata",
    description:
      "Inspect local recordings without sending audio. List durations, channels, rates, bit depths and codecs.",
    inputSchema: {
      type: "object",
      properties: { path },
      required: ["path"],
      additionalProperties: false,
    },
  },
  {
    name: "audio_listen",
    description:
      "Hear local audio or a video soundtrack directly as native audio. Returns uncompressed PCM WAV, no loudness adjustment. Use successive windows for long files. Max 30 seconds total per call. Optional compare adds a second clip for A/B. Check the audio arrived before judging it.",
    inputSchema: { ...clip, properties: { ...clip.properties, compare: clip } },
  },
].map((t) => ({
  ...t,
  annotations: { readOnlyHint: true, openWorldHint: false },
}));
function check(b, msg) {
  if (!b) throw Error(msg);
}
function media(p) {
  check(typeof p === "string" && isAbsolute(p), "Use an absolute path");
  let f;
  try {
    f = realpathSync(p);
  } catch {
    throw Error("File not found");
  }
  check(
    ["Videos", "Music", "code"].some((r) =>
      f.startsWith(homedir() + "/" + r + "/"),
    ) &&
      !f.includes("/.") &&
      statSync(f).isFile(),
    "Local media must be in Videos, Music or code",
  );
  check(
    /^\.(wav|wave|mp3|mp4|m4a|flac|mov|mkv|aac|aif|aiff|opus|ogg|webm|m4v|mxf|caf)$/i.test(
      extname(f),
    ),
    "Unsupported media extension",
  );
  return f;
}
function run(name, args) {
  try {
    return execFileSync(name, args, {
      timeout: 30000,
      maxBuffer: 16000000,
      stdio: ["ignore", "pipe", "pipe"],
    });
  } catch {
    throw Error("Media read failed. Check the file, audio stream and range.");
  }
}
const input = (f) => [
  "-v",
  "error",
  "-protocol_whitelist",
  "file",
  "-format_whitelist",
  "wav,mp3,mov,mp4,m4a,3gp,3g2,mj2,flac,matroska,webm,ogg,aac,aiff,mxf,caf",
  "-i",
  f,
];
function inspect(f) {
  const x = JSON.parse(
    run("ffprobe", [
      ...input(f),
      "-select_streams",
      "a",
      "-show_entries",
      "format=duration,size:stream=codec_name,channels,channel_layout,bits_per_sample,bits_per_raw_sample,sample_rate,duration",
      "-of",
      "json",
    ]),
  );
  check(x.streams?.length, "No audio stream");
  return x;
}
const note = (x) => ({ type: "text", text: JSON.stringify(x) });
function prepare(o) {
  check(
    o && Object.keys(o).every((k) => Object.hasOwn(clip.properties, k)),
    "Invalid clip options",
  );
  const { path, start = 0, stream = 0, channel = "stereo" } = o;
  const f = media(path),
    info = inspect(f),
    s = info.streams[stream];
  check(Number.isInteger(stream) && s, "Invalid stream");
  check(clip.properties.channel.enum.includes(channel), "Invalid channel");
  check(channel !== "right" || s.channels >= 2, "Mono has no right channel");
  const duration = Number(s.duration || info.format.duration) || null;
  const end = o.end ?? Math.min(start + 20, duration ?? Infinity);
  check(
    Number.isFinite(start) &&
      Number.isFinite(end) &&
      start >= 0 &&
      end - start >= 0.05 &&
      end - start <= 30 &&
      (!duration || end <= duration + 0.001),
    "Choose 0.05–30 seconds inside the file",
  );
  return { f, start, end, channel, stream, duration, s };
}
function listen({ f, start, end, channel, stream, duration, s }, index) {
  const channels = channel === "stereo" && s.channels > 1 ? 2 : 1;
  const rate = Math.min(48000, Number(s.sample_rate));
  const pan =
    channel === "left" || channel === "right"
      ? ["-af", "pan=mono|c0=c" + Number(channel === "right")]
      : [];
  const pcm = run("ffmpeg", [
    "-nostdin",
    "-xerror",
    "-ss",
    String(start),
    ...input(f),
    "-map",
    "0:a:" + stream,
    "-t",
    String(end - start),
    ...pan,
    "-ac",
    String(channels),
    "-ar",
    String(rate),
    "-f",
    "s16le",
    "pipe:1",
  ]);
  const frames = pcm.length / (2 * channels),
    actualEnd = start + frames / rate;
  check(
    frames >= 0.025 * rate && Math.abs(actualEnd - end) < 0.05,
    "Incomplete audio. Check the source duration and requested bounds.",
  );
  const h = Buffer.alloc(44);
  h.write("RIFF");
  h.writeUInt32LE(36 + pcm.length, 4);
  h.write("WAVEfmt ", 8);
  h.writeUInt32LE(16, 16);
  h.writeUInt16LE(1, 20);
  h.writeUInt16LE(channels, 22);
  h.writeUInt32LE(rate, 24);
  h.writeUInt32LE(rate * channels * 2, 28);
  h.writeUInt16LE(2 * channels, 32);
  h.writeUInt16LE(16, 34);
  h.write("data", 36);
  h.writeUInt32LE(pcm.length, 40);
  return [
    note({
      clip: index ? "B" : "A",
      start,
      end: actualEnd,
      duration,
      channel,
      channels,
      rate,
      frames,
      more: duration === null ? null : actualEnd < duration - 0.001,
    }),
    {
      type: "audio",
      mimeType: "audio/wav",
      data: Buffer.concat([h, pcm]).toString("base64"),
    },
  ];
}
function call({ name, arguments: args }) {
  if (name === "audio_metadata") return [note(inspect(media(args.path)))];
  check(name === "audio_listen", "Unknown tool");
  const { compare, ...a } = args;
  const inputs = compare ? [prepare(a), prepare(compare)] : [prepare(a)];
  check(
    inputs.reduce((n, c) => n + c.end - c.start, 0) <= 30.00001,
    "Maximum 30 seconds combined. Give explicit end times.",
  );
  return inputs.flatMap(listen);
}
function send(id, result, error) {
  process.stdout.write(
    JSON.stringify({ jsonrpc: "2.0", id, result, error }) + "\n",
  );
}
for await (const line of createInterface({
  input: process.stdin,
  crlfDelay: Infinity,
})) {
  let req;
  try {
    req = JSON.parse(line);
  } catch {
    send(null, undefined, { code: -32700, message: "Parse error" });
    continue;
  }
  const { id, method, params } = req || {};
  if (id === undefined) continue;
  if (method === "initialize")
    send(id, {
      protocolVersion: [
        "2024-11-05",
        "2025-03-26",
        "2025-06-18",
        "2025-11-25",
      ].includes(params?.protocolVersion)
        ? params.protocolVersion
        : "2025-06-18",
      capabilities: { tools: {} },
      serverInfo: { name: "local-audio", version: "0.1.0" },
    });
  else if (method === "ping") send(id, {});
  else if (method === "tools/list") send(id, { tools });
  else if (method === "tools/call") {
    try {
      send(id, { content: call(params) });
    } catch (e) {
      send(id, { isError: true, content: [note({ error: e.message })] });
    }
  } else send(id, undefined, { code: -32601, message: "Method not found" });
}
