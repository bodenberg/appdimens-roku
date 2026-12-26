// Adapter for the shared conformance cases (github.com/bodenberg/appdimens, conformance/run.py):
//   python3 <hub>/conformance/run.py -- node tests/conformance.mjs
// Packages the library with tests/conformance/Main.brs and the requests, and runs it in brs-cli (brs-engine).
import { spawnSync, execFileSync } from "node:child_process";
import { cpSync, mkdirSync, rmSync, writeFileSync } from "node:fs";
import { join, dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const [requests, answers] = process.argv.slice(-2).map((p) => resolve(p));
const channel = join(root, "build", "conformance");
rmSync(channel, { recursive: true, force: true });
mkdirSync(channel, { recursive: true });
cpSync(join(root, "tests", "manifest"), join(channel, "manifest"));
cpSync(join(root, "source"), join(channel, "source"), { recursive: true });
cpSync(join(root, "tests", "conformance", "Main.brs"), join(channel, "source", "Main.brs"));
cpSync(requests, join(channel, "requests.jsonl"));
rmSync(channel + ".zip", { force: true });
execFileSync("zip", ["-qr", channel + ".zip", "."], { cwd: channel });

const run = spawnSync(join(root, "node_modules", ".bin", "brs-cli"), [channel + ".zip"], { encoding: "utf8", maxBuffer: 1 << 28, timeout: 900000 });
const lines = (run.stdout || "").split("\n");
writeFileSync(answers, lines.filter((l) => l.startsWith("ANSWER ")).map((l) => l.slice(7) + "\n").join(""));
const other = lines.filter((l) => !l.startsWith("ANSWER ") && !l.startsWith("AppDimens: ") && !/Network Gateway|spawnSync ip/.test(l) && l.trim());
if (other.length) console.log(other.slice(0, 40).join("\n"));
if (run.error || run.status) console.error(run.error || run.stderr);
