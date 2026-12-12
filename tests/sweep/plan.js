'use strict';

// The shards of a sweep, for the matrix of the "Accessibility sweep"
// workflow: how many pages, and so how many shards of SHARD_SIZE.
// Prints `shards=[0,1,...]` and `pages=N` for $GITHUB_OUTPUT.
//
//   SAMPLE=300 SHARD_SIZE=1000 node tests/sweep/plan.js

const BASE_URL = (process.env.BASE_URL || 'https://natshah.com').replace(/\/$/, '');
const SITEMAP_URL = process.env.SITEMAP_URL || `${BASE_URL}/sitemap.xml`;
const SHARD_SIZE = Number(process.env.SHARD_SIZE || 1000);
const SAMPLE = Number(process.env.SAMPLE || 0);

async function count(url) {
  const res = await fetch(url, { headers: { 'User-Agent': 'natshahcom-automated-testing sweep' } });
  if (!res.ok) throw new Error(`${url} answered ${res.status}`);
  const xml = await res.text();
  const locs = [...xml.matchAll(/<loc>\s*([^<\s]+)\s*<\/loc>/g)].map((m) => m[1]);
  if (/<sitemapindex/.test(xml)) {
    let n = 0;
    for (const loc of locs) n += await count(loc.replace(/^https?:\/\/[^/]+/, BASE_URL));
    return n;
  }
  return new Set(locs).size;
}

(async () => {
  let pages = await count(SITEMAP_URL);
  if (SAMPLE > 0) pages = Math.min(pages, SAMPLE);
  const shards = Array.from({ length: Math.max(1, Math.ceil(pages / SHARD_SIZE)) }, (_, i) => i);
  console.log(`pages=${pages}`);
  console.log(`shards=${JSON.stringify(shards)}`);
})().catch((e) => { console.error(e); process.exit(2); });
