// Pisces Swap on Vercel: run the upstream Node server as a function for /v1/*.
// Static files are served from web/ (see vercel.json outputDirectory).
// Board/demand storage is in-memory on serverless (ephemeral per instance).
process.env.SWAP_DEMAND_DB = process.env.SWAP_DEMAND_DB || ':memory:';
const { makeServer, readConfig } = await import('../server.mjs');
const server = makeServer(readConfig());
export default function handler(req, res) {
  try {
    const url = new URL(req.url, 'http://localhost');
    const p = url.searchParams.get('path');
    if (p) {
      url.searchParams.delete('path');
      req.url = '/' + p.replace(/^\/+/, '') + (url.search || '');
    }
  } catch {}
  server.emit('request', req, res);
}
