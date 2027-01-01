/* Brewlog (Flutter web) static server: serves ./build/web with SPA fallback.
 *
 * Cache policy matters here: a CDN (Cloudflare) sits in front of this server and
 * caches .js for hours by default. Only engine-level immutable files
 * (/canvaskit/) get long caching; everything else is revalidated so a redeploy
 * is visible immediately. `tool/hash_entrypoint.mjs` renames main.dart.js to
 * main.<hash>.js after every build.
 */
const ROOT = new URL("./build/web/", import.meta.url).pathname;

Bun.serve({
  port: Number(process.env.PORT || 8088),
  hostname: process.env.HOST || "127.0.0.1",
  async fetch(req) {
    const url = new URL(req.url);
    let path: string;
    try {
      path = decodeURIComponent(url.pathname);
    } catch {
      return new Response("Bad request", { status: 400 });
    }
    if (path.endsWith("/")) path += "index.html";
    const rel = path.replace(/^\/+/, "");
    if (rel.includes("..")) return new Response("Bad request", { status: 400 });

    const file = Bun.file(ROOT + rel);
    if (await file.exists()) {
      const headers: Record<string, string> = {};
      if (path.startsWith("/canvaskit/")) {
        headers["cache-control"] = "public, max-age=31536000, immutable";
      } else {
        headers["cache-control"] = "no-cache, must-revalidate";
      }
      if (path.endsWith(".js")) headers["content-type"] = "text/javascript; charset=utf-8";
      return new Response(file, { headers });
    }
    // SPA fallback for non-file paths
    if (!(rel.split("/").pop() || "").includes(".")) {
      return new Response(Bun.file(ROOT + "index.html"), {
        headers: { "content-type": "text/html; charset=utf-8", "cache-control": "no-cache, must-revalidate" },
      });
    }
    return new Response("Not found", { status: 404, headers: { "cache-control": "no-store" } });
  },
});

console.log(`brewlog flutter serving ${ROOT} on http://${process.env.HOST || "127.0.0.1"}:${process.env.PORT || 8088}`);
