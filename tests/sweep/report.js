'use strict';

// One report from the shards of a sweep: tests/reports/sweep/report.json and
// report.md, the pages that fail, by rule. Exits 1 when an AA page fails.
//
//   node tests/sweep/report.js [folder with the shard-*.json files]

const fs = require('fs');
const path = require('path');

const dir = process.argv[2] || path.join(__dirname, '..', 'reports', 'sweep');
const files = fs.readdirSync(dir, { recursive: true })
  .filter((f) => /(^|\/)(shard-\d+|sweep)\.json$/.test(f))
  .map((f) => path.join(dir, f));
if (!files.length) {
  console.error(`no shard-*.json or sweep.json in ${dir}`);
  process.exit(2);
}

const shards = files.map((f) => JSON.parse(fs.readFileSync(f, 'utf8')));
const level = shards[0].level;
const all = {
  level,
  baseUrl: shards[0].baseUrl,
  widths: shards[0].widths,
  shards: shards.length,
  pages: shards.reduce((a, s) => a + s.pages, 0),
  checked: shards.reduce((a, s) => a + s.checked, 0),
  failures: shards.flatMap((s) => s.failures),
};
const byRule = {};
for (const f of all.failures) {
  for (const v of f.violations) {
    byRule[v.rule] = byRule[v.rule] || { rule: v.rule, impact: v.impact, help: v.help, views: 0, pages: [] };
    byRule[v.rule].views += 1;
    byRule[v.rule].pages.push(`${f.path} (${f.width} px): ${v.targets.slice(0, 2).join(', ') || v.help}`);
  }
}
all.byRule = Object.fromEntries(Object.values(byRule).map((r) => [r.rule, r.views]));
fs.writeFileSync(path.join(dir, 'report.json'), JSON.stringify(all, null, 1));

const lines = [
  `# Accessibility sweep, WCAG 2.2 ${level}`,
  '',
  `${all.checked} of ${all.pages} pages of ${all.baseUrl} checked at ${all.widths.join(' and ')} px, in ${all.shards} shard(s).`,
  '',
  all.failures.length
    ? `**${all.failures.length} page views fail.**`
    : '**Every page passes.**',
  '',
];
for (const r of Object.values(byRule).sort((a, b) => b.views - a.views)) {
  lines.push(`## ${r.rule} (${r.impact}): ${r.views} page views`, '', r.help, '');
  for (const p of r.pages.slice(0, 200)) lines.push(`- ${p}`);
  if (r.pages.length > 200) lines.push(`- ... and ${r.pages.length - 200} more (report.json)`);
  lines.push('');
}
fs.writeFileSync(path.join(dir, 'report.md'), lines.join('\n'));
if (process.env.GITHUB_STEP_SUMMARY) fs.appendFileSync(process.env.GITHUB_STEP_SUMMARY, lines.slice(0, 400).join('\n') + '\n');
console.log(lines.slice(0, 6).join('\n'));
console.log(`report: ${path.join(dir, 'report.md')}`);
process.exit(all.failures.length && level === 'AA' ? 1 : 0);
