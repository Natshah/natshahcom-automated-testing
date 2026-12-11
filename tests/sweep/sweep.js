'use strict';

// The full accessibility sweep: every page of the sitemap, or a sample, or a
// shard of it, through the axe audit of WCAG 2.2 AA (or AAA, as a report).
//
// It is not part of `npm test`. It runs by hand, here or in the
// "Accessibility sweep" workflow, which is never scheduled. Against the live
// site it is gentle: one page at a time and a pause of PACE_MS (3 s) after
// each one.
//
//   node tests/sweep/sweep.js                     every page of https://natshah.com/sitemap.xml
//   SAMPLE=200 node tests/sweep/sweep.js          200 pages picked at random (SEED=1 keeps the pick)
//   SHARD=3 SHARD_SIZE=1000 node tests/sweep/sweep.js   pages 3000 to 3999 of the sitemap
//   BASE_URL=https://natshahcom.ddev.site WORKERS=4 PACE_MS=0 node tests/sweep/sweep.js
//                                                 a local copy of the site: the sitemap's pages,
//                                                 asked at the local address; never live
//   URLS_FILE=pages.txt node tests/sweep/sweep.js only the paths of a file, one a line, each
//                                                 with the status it should answer when not 200
//                                                 ("/no-such-page 404")
//   LEVEL=AAA node tests/sweep/sweep.js           the AAA report: it never fails the run
//
// It writes tests/reports/sweep/<NAME>.json (NAME is "sweep", or "shard-<n>")
// with the pages checked and every violation by page, width and rule, and a
// screenshot of the first screen of each failing page (SCREENSHOTS=0: none).
// It exits 1 when an AA page fails, so a workflow job fails with it.

const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');
const { AxeBuilder } = require('@axe-core/playwright');

const TAGS = {
  AA: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'],
  AAA: ['wcag2a', 'wcag2aa', 'wcag2aaa', 'wcag21a', 'wcag21aa', 'wcag21aaa', 'wcag22aa', 'wcag22aaa'],
};

const env = process.env;
const BASE_URL = (env.BASE_URL || 'https://natshah.com').replace(/\/$/, '');
const SITEMAP_URL = env.SITEMAP_URL || `${BASE_URL}/sitemap.xml`;
const LEVEL = (env.LEVEL || 'AA').toUpperCase();
const WIDTHS = (env.WIDTHS || '1366,390').split(',').map(Number);
const PACE_MS = Number(env.PACE_MS ?? 3000);
// The home page's teasers fade in: the audit waits until they are opaque.
const SETTLE_MS = Number(env.SETTLE_MS ?? 1500);
const WORKERS = Math.max(1, Number(env.WORKERS || 1));
const SHARD = env.SHARD === undefined || env.SHARD === '' ? null : Number(env.SHARD);
const SHARD_SIZE = Number(env.SHARD_SIZE || 1000);
const SAMPLE = Number(env.SAMPLE || 0);
const SCREENSHOTS = env.SCREENSHOTS !== '0';
// Out of scope: the documents of other sites shown in a frame, which the
// site cannot change: the YouTube player inside Drupal's oEmbed iframe, and
// the YouTube, SlideShare, Kindle and link-preview embeds of the content.
// The audit leaves those frames out; a second pass with no exclusion checks
// that every frame has a name and keeps its focusable content reachable.
const EXCLUDE = [
  ['iframe.media-oembed-content', '#media-oembed-iframe'],
  'iframe[src*="youtube.com"]',
  'iframe[src*="youtube-nocookie.com"]',
  'iframe[src*="slideshare.net"]',
  'iframe[src*="read.amazon.com"]',
  'iframe[src*="if-cdn.com"]',
  'iframe[src*="iframe.ly"]',
];
const FRAME_RULES = ['frame-title', 'frame-title-unique', 'frame-focusable-content'];
const OUT_DIR = env.OUT_DIR || path.join(__dirname, '..', 'reports', 'sweep');
const NAME = env.NAME || (SHARD === null ? 'sweep' : `shard-${SHARD}`);

if (!TAGS[LEVEL]) {
  console.error(`LEVEL is AA or AAA, not ${LEVEL}`);
  process.exit(2);
}

// The paths of the sitemap's pages. A sitemap index is followed one level.
async function sitemapPaths(url) {
  const res = await fetch(url, { headers: { 'User-Agent': 'natshahcom-automated-testing sweep' } });
  if (!res.ok) throw new Error(`${url} answered ${res.status}`);
  const xml = await res.text();
  const locs = [...xml.matchAll(/<loc>\s*([^<\s]+)\s*<\/loc>/g)].map((m) => m[1].replace(/&amp;/g, '&'));
  if (/<sitemapindex/.test(xml)) {
    const all = [];
    for (const loc of locs) all.push(...await sitemapPaths(loc.replace(/^https?:\/\/[^/]+/, BASE_URL)));
    return all;
  }
  // The sitemap names the live addresses: keep the path, ask BASE_URL.
  return locs.map((loc) => loc.replace(/^https?:\/\/[^/]+/, '') || '/');
}

// A random pick that SEED repeats.
function sample(list, n, seed) {
  let s = Number(seed) || Date.now();
  const rand = () => ((s = (s * 1103515245 + 12345) % 2147483648) / 2147483648);
  const copy = list.slice();
  for (let i = copy.length - 1; i > 0; i--) {
    const j = Math.floor(rand() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy.slice(0, n);
}

async function pages() {
  let list = env.URLS_FILE
    ? fs.readFileSync(env.URLS_FILE, 'utf8').split('\n').map((l) => l.trim()).filter((l) => l && !l.startsWith('#'))
    : await sitemapPaths(SITEMAP_URL);
  list = [...new Set(list)];
  if (SAMPLE > 0) list = sample(list, SAMPLE, env.SEED);
  if (SHARD !== null) list = list.slice(SHARD * SHARD_SIZE, (SHARD + 1) * SHARD_SIZE);
  return list;
}

async function audit(context, line, width, shotDir) {
  const [pagePath, expected = '200'] = line.split(/\s+/);
  const page = await context.newPage();
  const found = [];
  let status = 0;
  try {
    const res = await page.goto(BASE_URL + pagePath, { waitUntil: 'load', timeout: 120000 });
    status = res ? res.status() : 0;
    await page.waitForTimeout(SETTLE_MS);
    let builder = new AxeBuilder({ page }).withTags(TAGS[LEVEL]);
    for (const frame of EXCLUDE) builder = builder.exclude(frame);
    const result = await builder.analyze();
    const frames = await new AxeBuilder({ page }).withRules(FRAME_RULES).analyze();
    const seen = new Set(result.violations.map((v) => v.id));
    for (const v of result.violations.concat(frames.violations.filter((f) => !seen.has(f.id)))) {
      found.push({
        rule: v.id,
        impact: v.impact,
        help: v.help,
        count: v.nodes.length,
        targets: v.nodes.slice(0, 5).map((n) => n.target.join(' ')),
      });
    }
    if (found.length && SCREENSHOTS) {
      const file = `${pagePath.replace(/[^a-z0-9]+/gi, '_').slice(0, 80) || 'front'}-${width}.jpg`;
      await page.screenshot({ path: path.join(shotDir, file), type: 'jpeg', quality: 50 });
    }
  } catch (e) {
    found.push({ rule: 'page-error', impact: 'critical', help: String(e.message).split('\n')[0], count: 1, targets: [] });
  } finally {
    await page.close();
  }
  if (String(status) !== expected) found.push({ rule: 'http-status', impact: 'critical', help: `HTTP ${status}, not ${expected}`, count: 1, targets: [] });
  return found;
}

(async () => {
  const list = await pages();
  const shotDir = path.join(OUT_DIR, `${NAME}-screenshots`);
  fs.mkdirSync(shotDir, { recursive: true });
  console.log(`${LEVEL} sweep of ${list.length} pages of ${BASE_URL} at ${WIDTHS.join(' and ')} px, ${WORKERS} at a time, ${PACE_MS} ms apart`);

  const browser = await chromium.launch();
  const report = { level: LEVEL, baseUrl: BASE_URL, widths: WIDTHS, started: new Date().toISOString(), pages: list.length, checked: 0, failures: [] };
  const started = Date.now();

  let next = 0;
  async function worker(id) {
    const ctx = {};
    for (const w of WIDTHS) {
      ctx[w] = await browser.newContext({ viewport: { width: w, height: w > 500 ? 900 : 844 }, ignoreHTTPSErrors: true, reducedMotion: 'no-preference' });
    }
    while (next < list.length) {
      const i = next++;
      const p = list[i];
      for (const w of WIDTHS) {
        let found = await audit(ctx[w], p, w, shotDir);
        // A page that did not load (a time-out, a 5xx of a busy host) is
        // asked once more, 10 s later; the audit's own findings never are.
        if (found.some((f) => f.rule === 'page-error' || (f.rule === 'http-status' && !/ not 404$/.test(f.help)))) {
          await new Promise((r) => setTimeout(r, 10000));
          found = await audit(ctx[w], p, w, shotDir);
          if (found.length) found.forEach((f) => { f.retried = true; });
        }
        if (found.length) {
          report.failures.push({ path: p, width: w, violations: found });
          console.log(`  FAIL ${w}px ${p}: ${found.map((f) => `${f.rule}(${f.count})`).join(' ')}`);
        }
        if (PACE_MS) await new Promise((r) => setTimeout(r, PACE_MS));
      }
      report.checked++;
      if (report.checked % 100 === 0) {
        const rate = (Date.now() - started) / report.checked;
        console.log(`  ${report.checked}/${list.length} pages, ${report.failures.length} failing, about ${Math.round(rate * (list.length - report.checked) / 60000)} min left`);
      }
    }
    for (const w of WIDTHS) await ctx[w].close();
  }
  await Promise.all(Array.from({ length: WORKERS }, (_, i) => worker(i)));
  await browser.close();

  report.finished = new Date().toISOString();
  const byRule = {};
  for (const f of report.failures) for (const v of f.violations) byRule[v.rule] = (byRule[v.rule] || 0) + 1;
  report.byRule = byRule;
  fs.writeFileSync(path.join(OUT_DIR, `${NAME}.json`), JSON.stringify(report, null, 1));
  if (!fs.readdirSync(shotDir).length) fs.rmdirSync(shotDir);
  console.log(`${report.checked} pages checked, ${report.failures.length} page views fail: ${JSON.stringify(byRule)}`);
  console.log(`report: ${path.join(OUT_DIR, `${NAME}.json`)}`);
  process.exit(report.failures.length && LEVEL === 'AA' ? 1 : 0);
})().catch((e) => { console.error(e); process.exit(2); });
