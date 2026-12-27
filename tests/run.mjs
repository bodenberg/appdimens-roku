// Packages the test channel (library + tests) and runs it in brs-cli (brs-engine).
// Exit code 0 only when the suite prints "APPDIMENS RESULT: OK".
import { execFileSync } from "node:child_process";
import { cpSync, mkdirSync, rmSync, existsSync, readFileSync, writeFileSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const out = join(root, "build", "tests-channel");
rmSync(out, { recursive: true, force: true });
mkdirSync(join(out, "source"), { recursive: true });
mkdirSync(join(out, "tests"), { recursive: true });
cpSync(join(root, "tests", "manifest"), join(out, "manifest"));
cpSync(join(root, "source"), join(out, "source"), { recursive: true });
cpSync(join(root, "tests", "source"), join(out, "source"), { recursive: true });
for (const f of ["golden.json", "custom-strategy-fixture.json"]) {
  if (existsSync(join(root, "tests", f))) cpSync(join(root, "tests", f), join(out, "tests", f));
}
const zip = join(root, "build", "tests-channel.zip");
rmSync(zip, { force: true });
execFileSync("zip", ["-qr", zip, "."], { cwd: out });
const cli = join(root, "node_modules", ".bin", "brs-cli");
let text = "";
try {
  text = execFileSync(cli, [zip], { encoding: "utf8", stdio: ["ignore", "pipe", "pipe"], timeout: 600000 });
} catch (e) {
  text = (e.stdout || "") + (e.stderr || "");
}
const clean = (t) => t.split("\n").filter((l) => !/Network Gateway|spawnSync ip/.test(l)).join("\n");
console.log(clean(text));
let ok = /APPDIMENS RESULT: OK/.test(text);

// Packages examples/<name> with the library, under a ui_resolutions value, and returns what it prints.
function runExample(name, resolutions, main, timeout = 120000) {
  const dir = join(root, "build", name + "-" + resolutions.replace(",", "-"));
  rmSync(dir, { recursive: true, force: true });
  cpSync(join(root, "examples", name), dir, { recursive: true });
  cpSync(join(root, "source"), join(dir, "source"), { recursive: true });
  if (main) cpSync(main, join(dir, "source", "main.brs"));
  writeFileSync(join(dir, "manifest"), readFileSync(join(dir, "manifest"), "utf8").replace(/ui_resolutions=.*/, "ui_resolutions=" + resolutions));
  const z = dir + ".zip";
  rmSync(z, { force: true });
  execFileSync("zip", ["-qr", z, "."], { cwd: dir });
  try { return clean(execFileSync(cli, [z], { encoding: "utf8", stdio: ["ignore", "pipe", "pipe"], timeout })); }
  catch (e) { return clean((e.stdout || "") + (e.stderr || "")); }
}

// SceneGraph example: a single ui_resolution (fhd) keeps 1920x1080 coordinates (firmware autoscale);
// "hd,fhd" follows the device (brs-engine simulates an HD device → 1280x720, sizes × 2/3).
for (const [res, expect] of [["fhd", "space=1920x1080 card=720 font=48"], ["hd,fhd", "space=1280x720 card=480 font=32"]]) {
  const line = runExample("hello", res).split("\n").find((l) => l.startsWith("HELLO READY")) || "(no output)";
  const pass = line.includes(expect);
  console.log(`example ui_resolutions=${res}: ${line} ${pass ? "OK" : "FAIL (want " + expect + ")"}`);
  ok = ok && pass;
}

// Gallery example: tests/gallery/main.brs opens each of its 7 pages on 5 screens with 2 font sizes.
for (const [res, unit] of [["fhd", 1], ["hd,fhd", 2 / 3]]) {
  const problems = [];
  const views = new Map();
  for (const line of runExample("gallery", res, join(root, "tests", "gallery", "main.brs"), 240000).split("\n")) {
    if (!line.startsWith("GALLERY ")) {
      if (/error|crash|strategies\.json|failed/i.test(line)) problems.push(line);
      continue;
    }
    const v = JSON.parse(line.slice(8));
    views.set([v.page, v.screen, v.font].join(), v.values);
    const bad = Object.entries(v.values).filter(([, n]) => !(Number.isFinite(n) && n > 0));
    if (bad.length) problems.push(`page ${v.page}, screen ${v.screen}: ${JSON.stringify(bad)}`);
  }
  const want = (what, got, expected) => {
    if (!(Math.abs(got - expected) < 0.01)) problems.push(`${what}: ${got}, want ${expected}`);
  };
  const at = (page, screen, font, name) => views.get([page, screen, font].join())?.[name];
  want("views", views.size, 70);
  want("strategies on a page", Object.keys(views.get("1,0,1") ?? {}).length, 12);
  want("sdp on a phone", at(1, 2, 1, "scaled: sdp(16)"), 16 * 360 / 300);
  want("sdpi in a split window", at(2, 4, 1, "sdpi(16)"), 16);
  want("sdpPh in portrait", at(2, 2, 1, "sdpPh(16)"), at(2, 2, 1, "hdp(16)"));
  want("pickOrientation in landscape", at(2, 3, 1, "pickOrientation(16, 24)"), 24 * 360 / 300);
  want("ssp follows the font size", at(3, 2, 1.6, "ssp(16)"), at(3, 2, 1, "ssp(16)") * 1.6);
  want("sem ignores the font size", at(3, 2, 1.6, "sem(16)"), at(3, 2, 1, "sem(16)"));
  want("the JSON multiplier", at(4, 2, 1, "JSON: brandDense"), at(4, 2, 1, "JSON: brand") * 0.85);
  want("reference mode", at(5, 0, 1, "reference"), 96 * unit);
  want("10 cm on a 43 inch TV", at(6, 0, 1, "43 inch TV"), (10 / 2.54) * (Math.hypot(1920, 1080) / 43) * unit);
  const sizes = [240, 480, 960].map((w) => at(6, 0, 1, `size in ${w}`));
  if (!(sizes[0] < sizes[1] && sizes[1] <= sizes[2])) problems.push(`fitted sizes: ${sizes}`);
  for (const w of [240, 480, 960]) {
    if (!(at(6, 0, 1, `text in ${w}`) <= at(6, 0, 1, `room in ${w}`))) problems.push(`the text leaves its box of ${w}`);
  }
  if (!(at(0, 0, 1, "bottom") <= at(0, 0, 1, "safeBottom"))) problems.push("departures leave the safe zone");
  console.log(`gallery ui_resolutions=${res}: ${views.size} views ${problems.length ? "FAIL\n  " + problems.join("\n  ") : "OK"}`);
  ok = ok && problems.length === 0;
}
process.exit(ok ? 0 : 1);
