#!/usr/bin/env node
// Post-build step for the Flutter web export.
//
// Flutter emits `main.dart.js` (and `flutter_bootstrap.js`) with fixed names, so a
// CDN in front of the app (Cloudflare) will happily cache them for hours and serve
// a stale app after a redeploy. This script content-hashes the entrypoint and
// rewrites the references, so every deploy gets a brand new URL:
//
//   main.dart.js            -> main.<hash>.js
//   flutter_bootstrap.js    -> referenced from index.html as flutter_bootstrap.js?v=<hash>
//   flutter_service_worker.js -> RESOURCES map updated too
//
// Run after `flutter build web --release`:  node tool/hash_entrypoint.mjs
import { createHash } from "node:crypto";
import { readFileSync, writeFileSync, renameSync, existsSync } from "node:fs";
import { join } from "node:path";

const dir = process.argv[2] || "build/web";
const entry = join(dir, "main.dart.js");
const manifest = join(dir, "postbuild.json");

if (!existsSync(entry)) {
  console.error(`missing ${entry} — run "flutter build web --release" first`);
  process.exit(1);
}

const hash = createHash("sha256").update(readFileSync(entry)).digest("hex").slice(0, 10);
const hashed = `main.${hash}.js`;
renameSync(entry, join(dir, hashed));

for (const file of ["flutter_bootstrap.js", "flutter_service_worker.js"]) {
  const p = join(dir, file);
  if (!existsSync(p)) continue;
  let s = readFileSync(p, "utf8");
  s = s.split("main.dart.js").join(hashed);
  s = s.replace(/main\.[0-9a-f]{10}\.js/g, hashed);
  writeFileSync(p, s);
}

const indexPath = join(dir, "index.html");
if (existsSync(indexPath)) {
  let s = readFileSync(indexPath, "utf8");
  s = s.replace(/flutter_bootstrap\.js(\?v=[^"']*)?/g, `flutter_bootstrap.js?v=${hash}`);
  writeFileSync(indexPath, s);
}

writeFileSync(manifest, JSON.stringify({ hash, entrypoint: hashed, builtAt: new Date().toISOString() }, null, 2));
console.log(`entrypoint hashed: ${hashed}`);
