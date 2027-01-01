// Minimal static server for the Playwright E2E suite. Serves ../build/web with
// the same no-cache policy as ../server.ts (the production Bun server).
import { createServer } from 'node:http';
import { readFile, stat } from 'node:fs/promises';
import { extname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(fileURLToPath(new URL('.', import.meta.url)), '..', 'build', 'web');
const PORT = Number(process.env.PORT || 8088);
const HOST = process.env.HOST || '127.0.0.1';

const TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.wasm': 'application/wasm',
  '.css': 'text/css; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
};

createServer(async (req, res) => {
  try {
    const url = new URL(req.url, `http://${req.headers.host}`);
    const rel = decodeURIComponent(url.pathname).replace(/^\/+/, '');
    if (rel.includes('..')) {
      res.writeHead(400, { 'content-type': 'text/plain' });
      res.end('Bad request');
      return;
    }
    const candidates = [];
    if (rel && !rel.endsWith('/')) candidates.push(rel);
    candidates.push(rel ? `${rel.replace(/\/+$/, '')}/index.html` : 'index.html');
    if (!rel.split('/').pop()?.includes('.')) candidates.push('index.html');

    let file = null;
    for (const c of candidates) {
      const p = join(ROOT, c);
      const info = await stat(p).catch(() => null);
      if (info?.isFile()) {
        file = { path: p, rel: c };
        break;
      }
    }
    if (!file) {
      res.writeHead(404, { 'content-type': 'text/plain' });
      res.end('Not found');
      return;
    }
    res.writeHead(200, {
      'content-type': TYPES[extname(file.path)] || 'application/octet-stream',
      'cache-control': file.rel.startsWith('canvaskit/') ? 'public, max-age=31536000, immutable' : 'no-cache, must-revalidate',
    });
    res.end(await readFile(file.path));
  } catch (err) {
    res.writeHead(500, { 'content-type': 'text/plain' });
    res.end(String(err?.message || err));
  }
}).listen(PORT, HOST, () => console.log(`e2e server: http://${HOST}:${PORT} -> ${ROOT}`));
