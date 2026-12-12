# Natshah.com Automated Testing

[![Github Actions](https://github.com/Natshah/natshahcom-automated-testing/actions/workflows/github-actions.yml/badge.svg)](https://github.com/Natshah/natshahcom-automated-testing/actions/workflows/github-actions.yml)

A public example of testing a real multilingual Drupal site with [webship-js](https://www.npmjs.com/package/webship-js) and [@webship-js/drupal-core-steps](https://www.npmjs.com/package/@webship-js/drupal-core-steps): the scenarios in `tests/features/` test [https://natshah.com](https://natshah.com) (Drupal 11, Varbase, 76 languages) the way an **anonymous visitor** uses it, on a desktop and on a phone.

The suite tests only the public site. It never logs in, never opens a login or an administration page, never creates an account and never sends a form: on the contact form it checks the fields and what the browser says of a value, nothing more. It holds no account, no password and no secret. It is written to be copied: take the structure, the configuration and the steps, and write the scenarios of your own site.

It is the natshah.com counterpart of [webshipco/webshipco-automated-testing](https://github.com/webshipco/webshipco-automated-testing), which tests https://webship.co.

## Install, from nothing to a green run

You need [Node.js](https://nodejs.org/) 24 or later (the CI uses Node.js 24 and 26) and git.

```bash
git clone https://github.com/Natshah/natshahcom-automated-testing.git
cd natshahcom-automated-testing
npm ci
npx playwright install --with-deps chromium
npm run test:dry-run
npm test
```

- `npm ci` installs the exact versions of `package-lock.json`: webship-js 2.0.20, @webship-js/drupal-core-steps 2.2.7, cucumber-js and Playwright.
- `npx playwright install --with-deps chromium` installs the browser and the system libraries it needs (they ask for `sudo` on a desktop; on a machine that already has them, `npx playwright install chromium` is enough).
- `npm run test:dry-run` reads every scenario without opening a browser: it fails on a step that has no definition (undefined) or more than one (ambiguous).
- `npm test` runs the suite against https://natshah.com, one scenario at a time.

The site under test is fixed in `cucumber.js`: https://natshah.com, the public site, and nothing else.

## Features

| Feature file | What it checks |
| --- | --- |
| `home-page.feature` | The title of the home page, the latest blog posts with their pictures, and a post opening from its title. |
| `main-menu.feature` | `@desktop`: the six sections of the main menu, each at its own address, each link opening its page. |
| `mobile-menu.feature` | `@mobile`: the Menu button opens the main menu, and a link of the open menu opens its page. |
| `blog.feature` | Twenty posts to a page, the pager, the second page, a post with its title, its type and its text. |
| `art.feature` | The art posts on one page, an art post with its picture, its alternative text and its saying. |
| `episodes.feature` | Ten episodes to a page, the pager, an episode with its title and its story. |
| `faqs.feature` | The questions with their answers folded, a question opening its answer, Expand all. |
| `cv.feature` | The sections of the CV, and its research paper as a PDF on the site. |
| `contact.feature` | The required fields of the contact form, the Send message button, the browser's own check of the email address. The form is never sent. |
| `footer.feature` | The copyright, the note for people and AI with its `/llms.txt` link, and the badge of this suite's daily run, in English and Arabic pages. |
| `languages.feature` | The language switcher with the 76 languages, choosing German on a post, Arabic right to left with its menu in Arabic, and Spanish, French, Simplified Chinese, Japanese, Hebrew and Persian with their direction. |
| `not-found.feature` | A missing page says it was not found and keeps the main menu. |
| `status-codes.feature` | 200 for each main page and two languages, 404 for a missing one, asked outside the browser. |
| `robots-and-sitemap.feature` | robots.txt for every crawler and its 30-second crawl delay for the AI crawlers; sitemap.xml answering with XML (asked with HEAD: it is over 100 MB). |
| `metatags.feature` | `og:url` and the canonical URL of each page are its own address, in English and in Arabic; the Open Graph tags of the home page and a post. |
| `accessibility.feature` | `@a11y`: language, landmarks, skip link, named buttons and fields, zoom, and a set of axe rules on the key pages, the Arabic home page among them. |
| `site-health.feature` | The front page, the Drupal 11 generator, core's JavaScript settings, no PHP or JavaScript error, the page cache for a visitor, no administration shown to a visitor. |
| `ai-readable-llms-txt.feature` | `/llms.txt` as Markdown with the site name, the slogan and the main and footer menus; how to ask for Markdown; no node number; other `.txt` addresses still not found. |
| `ai-readable-markdown.feature` | The Markdown version of a post, an art post, an episode, the FAQs, the CV, a term and a translation at `<address>.md` and for `Accept: text/markdown`; HTML for browsers; the `noindex` header and the canonical link; the home page's Markdown at the root, `/index.md`, with the root as its address. |
| `ai-readable-footer.feature` | The note for people and AI under the copyright, in English and Arabic pages, on a desktop and on a phone, and the axe WCAG 2.2 AA audit of the note at 1366 and 390 px. |
| `accessibility-aa.feature` | `@wcag-aa`: the axe WCAG 2.2 AA audit (tags `wcag2a`, `wcag2aa`, `wcag21a`, `wcag21aa`, `wcag22aa`, which take in target size, 2.5.8) of one page per template, in English and Arabic, at 1366 px and at 390 px; an episode with its video's frame named; the 404 page. |
| `keyboard.feature` | `@wcag-aa`: the skip link as the first Tab stop, visible when focused, taking the focus to the main region, in English and Arabic; the Menu button and its menu by keyboard on a phone; the footer badge reached by Tab; every element reached with Tab showing a focus indicator that nothing covers (2.4.7, 2.4.11). |
| `accessibility-aaa.feature` | `@aaa`: the WCAG 2.2 AAA audit of the same pages, and AAA target size (44 by 44 px, 2.5.5). A report, not a gate: `npm test` leaves it out, `npm run test:aaa` runs it, and the CI runs it as a job that may fail. |

### Known issues of the site

A scenario that fails because of a defect of natshah.com is tagged `@known-issue` and says why under its title. `npm test` leaves these scenarios out (`not @known-issue and not @wip`), so the suite stays a guard against new failures; `npm run test:known-issues` runs only them, and each one passes once the site is fixed. Then remove its tag.

None at the moment. The last two, the empty target of the skip link (NATSHAH-7) and the colour contrast of the menu (NATSHAH-8), were fixed on the site on 2026-12-11, and their scenarios run in `npm test` again.

The skip-link step of webship-js knows the English words of a skip link only, so the Arabic home page is checked with the axe `bypass` rule instead (see `accessibility.feature`).

## WCAG 2.2 AA: the scope

The gate is **WCAG 2.2 level AA**, checked two ways:

- **Every day**, in `npm test`: `accessibility-aa.feature`, `keyboard.feature` and `accessibility.feature`, one page per template (home, blog, post, art, art post, episodes, episode, FAQs, CV, contact, privacy policy, a term, the 404 page), in English and Arabic, at 1366 and 390 px.
- **Every page**, by hand: the [accessibility sweep](.github/workflows/accessibility-sweep.yml) (`workflow_dispatch` only) reads the whole sitemap (over 12,000 pages in 76 languages), checks each page with axe at 1366 and 390 px, 3 seconds apart, in shards of about 1000 pages that run one after the other (each under six hours), and joins the shards in one report: `report.md`, `report.json` and the run's summary. It fails when one page fails AA. `sample` checks a random part of the sitemap instead; `level: AAA` runs the AAA audit as a report. Locally: `BASE_URL=… npm run sweep`, then `npm run sweep:report`; see `tests/sweep/sweep.js` for every setting.

Out of scope of the automated audit: the documents of other sites shown in a frame (the YouTube player, SlideShare, Kindle previews, link previews), which the site cannot change. Their frames are checked (a title, no `tabindex="-1"`), the inside is not.

axe finds about a third of WCAG's failures. The criteria a person checks are in [docs/wcag-manual-checks.md](docs/wcag-manual-checks.md), with how to check them on this site.

## The steps it uses

The steps come from three places, in this order in `cucumber.js`:

1. **webship-js** (the built-in steps): opening pages; the web-first assertions that wait for their answer (`"<selector>" should be visible`, `should have text`, `should contain text`, `should have a count of`, `should have attribute … with value …`, `should have value`); the named-selector steps (`I see visible main menu`, `I don't see menu button`, `When I click on menu button`), whose names are in `tests/selectors/natshah-com.json`; clicks by visible text (`When I click "[expand all]"`) and by CSS (`When I click on the element "…"`); the select step of the language switcher; the `@mobile` and `@desktop` viewports; and the field, link, path, page-language, API (status codes, headers, robots.txt, sitemap.xml with HEAD, `/llms.txt`, Markdown) and accessibility (axe) steps.
2. **@webship-js/drupal-core-steps**, where it fits a visitor: they read what Drupal core states, whatever the theme.

   | Step | Why |
   | --- | --- |
   | `I should see the page title "…"` | The heading of the main region, as Drupal renders it. |
   | `I should be on the front page` | `drupalSettings.path.isFront`: the front page as Drupal sees it, not a URL. |
   | `I should be on a "varbase_blog" page`, `I should be on a "post" page` | The content type of the page. |
   | `I should be on the 404 page` | Drupal's "Page not found" page. |
   | `I should see an image with the "…" alt text` | A picture by its alternative text. |
   | `the "…" meta tag should be / contain / not be "…"`, `the page should have the canonical URL "…"` | The metatags and the canonical link. |
   | `the site generator should be "Drupal 11"`, `the core JavaScript settings should be initialized`, `the page should not have PHP errors` | The health of the page a visitor gets. |
   | `the page should be served from the page cache` | `X-Drupal-Cache: HIT`: a visitor gets a cached page. |
   | `I should not see the toolbar`, `I should not see the local tasks` | A visitor sees no administration. |

   The steps of the pack that log in, create content or read the administration pages are not used: this suite is a visitor. `cucumber.js` gives the pack no `users`, and nothing needs one.
3. **This suite's own steps**, in `tests/step-definitions/visitor.steps.js`: `the field "…" should pass / fail the browser's validation` (the browser's own check of a value, nothing sent), `the images in "…" should be loaded`, and the keyboard steps webship-js does not have yet (noted for the step pack): `I tab to "…"`, `the focused element should show a focus indicator`, `every element I reach with the Tab key should show a focus indicator` and `every interactive target should be at least W by H pixels`.

The scenarios follow the practice of the book *Automated Functional Testing Recipes*: visibility with the visible and hidden steps rather than `I should see` (which ignores letter case and reads hidden text); waits that end as soon as the page is ready, never a sleep; fields by their label; no comment at the end of a step line; and every check proven red first, by changing its expectation and watching it fail, before it is trusted green.

## Gentle with a live site

natshah.com shares a small host with other sites.

- One scenario at a time: no parallel workers, and no retry that would hide a failure behind a second visit.
- A pause of 3 seconds after each page the browser opens.
- A fixed list of pages, no crawling; status codes, robots.txt, `/llms.txt` and the Markdown pages are asked with a plain GET, and sitemap.xml (over 100 MB) only with HEAD.
- No form is sent, no login is tried.
- The CI runs on a push or a pull request to `main`, by hand, and once a day at 04:37 UTC; one run at a time, Node.js 24 then Node.js 26, never together.

## Reports

Each run writes `tests/reports/cucumber_report.json` (cucumber's JSON) and `tests/reports/cucumber_report.html`, the HTML report webship-js builds when the run ends. A failed step leaves a screenshot and the page's HTML in `tests/screenshots/`. `npm run generate-reports -- --format pdf` builds a PDF from the JSON report. The CI keeps the reports and screenshots of each run as an artifact.

## Scripts

| Script | What it does |
| --- | --- |
| `npm test` | The suite, without the known issues. |
| `npm run test:dry-run` | Undefined and ambiguous steps, without a browser. |
| `npm run test:known-issues` | Only the scenarios tagged `@known-issue`. |
| `npm run test:headed` | The suite in a visible browser. |
| `npm run test:aaa` | The AAA report (`@aaa`): never a gate. |
| `npm run sweep` | The accessibility sweep of the sitemap (`BASE_URL`, `LEVEL`, `SAMPLE`, `SHARD`, `WORKERS`, `PACE_MS`: see `tests/sweep/sweep.js`). |
| `npm run sweep:report` | Joins the sweep's shards in one report. |
| `npm run generate-reports` | The HTML report from the JSON report, again (`--format pdf` or `all`). |

One feature: `npx cucumber-js tests/features/languages.feature`. One tag: `CUCUMBER_TAGS="@mobile and not @known-issue" npm test` (`CUCUMBER_TAGS` replaces the default expression).

## CI

The CI is [GitHub Actions](.github/workflows/github-actions.yml), the badge at the top of this page. It runs on a push and on a pull request to `main`, by hand, and once a day, one run at a time, on Node.js 24 and then on Node.js 26: `npm ci`, `npx playwright install --with-deps chromium`, `npm run test:dry-run` and `npm test`, with `SLOW_MO=0` (no pause between browser actions: nobody watches a CI run; locally the pause is 300 ms, 800 ms with `npm run test:headed`). The reports and the failure screenshots of each run stay 14 days as an artifact of the run. After the tests, the `aaa-report` job runs `npm run test:aaa`; it may fail without failing the run, and its report is an artifact too. The accessibility sweep is its own workflow, started by hand.

## Contributing

Issues and pull requests use the templates of `.github/`: the issue says the problem and the proposed resolution, the pull request says what changes and the tests it ran, and both end with the Checkpoints.

## Learn more

- webship-js: [github.com/webship/webship-js](https://github.com/webship/webship-js) and the documentation at [webship.co/docs](https://webship.co/docs).
- @webship-js/drupal-core-steps: [github.com/webship/drupal-core-steps](https://github.com/webship/drupal-core-steps).
- The book *Automated Functional Testing Recipes*: [github.com/webship/automated-functional-testing-recipes](https://github.com/webship/automated-functional-testing-recipes).
- The site under test: [natshah.com](https://natshah.com).
