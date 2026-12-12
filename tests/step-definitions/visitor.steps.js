'use strict';

// The steps of this suite, on top of webship-js and
// @webship-js/drupal-core-steps. Each step reads as a visitor would say it:
// no step names a site or a platform, so any of them can be copied into a
// suite for another site. Nothing here sends a form.

const { When, Then } = require('@cucumber/cucumber');
const assert = require('assert');

// A name of the selector registry (tests/selectors/natshah-com.json) stands
// for its CSS selector; anything else is a CSS selector already.
function selectorOf(world, nameOrSelector) {
  const registry = world.__selectorsCss || {};
  return registry[nameOrSelector] || nameOrSelector;
}

// Ask the page the same question every 100 ms until it gives the wanted
// answer or the time is up; return the last answer.
async function pollUntil(page, ask, isWanted, timeout) {
  const deadline = Date.now() + timeout;
  let answer = await ask();
  while (!isWanted(answer) && Date.now() < deadline) {
    await page.waitForTimeout(100);
    answer = await ask();
  }
  return answer;
}

/**
 * Assert what the browser's own validation (the Constraint Validation API)
 * says of a field, found by its label. Nothing is sent: the field is asked
 * whether its value would do, as the browser asks it before a form leaves
 * the page. A form may turn the browser's check off for its submit
 * (novalidate); each field still knows whether its value is acceptable.
 *
 * Example #1: Then the field "Your Email" should fail the browser's validation
 * Example #2: Then the field "Your Email" should pass the browser's validation
 * Example #3: When I fill in "Email" with "not an email address"
 *               Then the field "Email" should fail the browser's validation
 * Example #4: Then the field "Your Name" should fail the browser's validation
 * Example #5: Then the field "Subject" should pass the browser's validation
 */
Then(/^the field "([^"]*)" should (pass|fail) the browser's validation$/, async function (label, outcome) {
  const field = this.page.getByLabel(label, { exact: true }).first();
  try {
    await field.waitFor({ state: 'attached', timeout: 5000 });
  } catch {
    assert.fail(`No field labeled "${label}" was found on ${this.page.url()}.`);
  }
  const wanted = outcome === 'pass';
  const state = await pollUntil(
    this.page,
    () => field.evaluate((el) => ({ valid: el.validity.valid, message: el.validationMessage, value: el.value })),
    (s) => s.valid === wanted,
    5000
  );
  assert.strictEqual(
    state.valid,
    wanted,
    wanted
      ? `The browser refuses the value "${state.value}" of the field "${label}": ${state.message}`
      : `The browser accepts the value "${state.value}" of the field "${label}", expected it to refuse it.`
  );
});

/**
 * Assert every image inside an element has loaded: a missing or broken file
 * leaves an image with no natural width. Lazy images are scrolled into view
 * first, the way a visitor reaches them. The element is a name of the
 * selector registry or a CSS selector; it must hold at least one image.
 *
 * Example #1: Then the images in "latest posts" should be loaded
 * Example #2: Then the images in "#content" should be loaded
 * Example #3: Then the images in "footer" should be loaded
 * Example #4: Then the images in "main article" should be loaded
 * Example #5: Then the images in ".view-varbase-blog" should be loaded
 */
Then(/^the images in "([^"]*)" should be loaded$/, async function (nameOrSelector) {
  const selector = selectorOf(this, nameOrSelector);
  const images = this.page.locator(`${selector} img`);
  try {
    await images.first().waitFor({ state: 'attached', timeout: 5000 });
  } catch {
    assert.fail(`No image was found in "${nameOrSelector}" (${selector}) on ${this.page.url()}.`);
  }
  const count = await images.count();
  const broken = [];
  for (let i = 0; i < count; i += 1) {
    const image = images.nth(i);
    await image.scrollIntoViewIfNeeded({ timeout: 5000 }).catch(() => {});
    const loaded = await pollUntil(
      this.page,
      () => image.evaluate((el) => el.complete && el.naturalWidth > 0),
      (ok) => ok === true,
      5000
    );
    if (!loaded) broken.push(await image.getAttribute('src'));
  }
  assert.deepStrictEqual(broken, [], `${broken.length} of the ${count} images in "${nameOrSelector}" did not load: ${broken.join(', ')}`);
});

// What the page says of the element that has the keyboard focus: what it is,
// whether a focus indicator is drawn (an outline, a box shadow, or an outline
// or border that differs from the same element without the focus), and
// whether something else covers its centre. Read after two animation frames:
// the browser tells the page that the focus went into a frame from another
// site (window blur) a moment after the key press, and the page draws the
// frame's indicator then, before the visitor's next frame.
async function focusState(page) {
  await page.evaluate(() => new Promise((done) => requestAnimationFrame(() => requestAnimationFrame(done))));
  return page.evaluate(() => {
    const el = document.activeElement;
    if (!el || el === document.body) return null;
    const describe = (e) => `<${e.tagName.toLowerCase()}${e.id ? ` id="${e.id}"` : ''}${e.className && typeof e.className === 'string' ? ` class="${e.className.trim().split(/\s+/).slice(0, 3).join(' ')}"` : ''}>${(e.textContent || e.getAttribute('aria-label') || '').trim().slice(0, 40)}`;
    const cs = getComputedStyle(el);
    const outline = cs.outlineStyle !== 'none' && parseFloat(cs.outlineWidth) > 0;
    const shadow = cs.boxShadow && cs.boxShadow !== 'none';
    const rect = el.getBoundingClientRect();
    let obscured = false;
    let cover = '';
    const inside = rect.width > 0 && rect.height > 0
      && rect.bottom > 0 && rect.right > 0 && rect.top < innerHeight && rect.left < innerWidth;
    if (inside) {
      const x = Math.min(Math.max(rect.left + rect.width / 2, 0), innerWidth - 1);
      const y = Math.min(Math.max(rect.top + rect.height / 2, 0), innerHeight - 1);
      const top = document.elementFromPoint(x, y);
      if (top && top !== el && !el.contains(top) && !top.contains(el)) {
        obscured = true;
        cover = describe(top);
      }
    }
    return { what: describe(el), outline, shadow, indicator: outline || shadow, inside, obscured, cover,
      width: rect.width, height: rect.height };
  });
}

/**
 * Press Tab until the element has the keyboard focus, as a keyboard user
 * reaches it, and fail when it is not reached within the given number of
 * presses (40 by default).
 *
 * Example #1: When I tab to "button.navbar-toggler"
 * Example #2: When I tab to "a.skip-link"
 * Example #3: When I tab to "#edit-name" in 20 presses
 * Example #4: When I tab to "footer .ci-badge a"
 * Example #5: When I tab to "select" in 10 presses
 */
When(/^I tab to "([^"]*)"(?: in (\d+) presses)?$/, async function (nameOrSelector, presses) {
  const selector = selectorOf(this, nameOrSelector);
  const max = Number(presses || 40);
  for (let i = 0; i < max; i += 1) {
    await this.page.keyboard.press('Tab');
    const reached = await this.page.evaluate((sel) => {
      const el = document.activeElement;
      return !!el && el.matches(sel);
    }, selector);
    if (reached) return;
  }
  const state = await focusState(this.page);
  assert.fail(`"${nameOrSelector}" was not reached in ${max} presses of Tab; the focus is on ${state ? state.what : 'the page'}.`);
});

/**
 * Assert the element with the keyboard focus shows it (WCAG 2.4.7 Focus
 * Visible: an outline or a box shadow) and is not hidden behind other
 * content (2.4.11 Focus Not Obscured).
 *
 * Example #1: Then the focused element should show a focus indicator
 * Example #2: When I tab to "a.skip-link"
 *               Then the focused element should show a focus indicator
 * Example #3: When I press the key "Tab"
 *               Then the focused element should show a focus indicator
 * Example #4: When I tab to "button.navbar-toggler"
 *               Then the focused element should show a focus indicator
 * Example #5: When I tab to "footer .ci-badge a"
 *               Then the focused element should show a focus indicator
 */
Then(/^the focused element should show a focus indicator$/, async function () {
  const state = await focusState(this.page);
  assert.ok(state, 'Nothing has the keyboard focus.');
  assert.ok(state.indicator, `${state.what} has the focus and shows no focus indicator (no outline, no box shadow).`);
  assert.ok(!state.obscured, `${state.what} has the focus and is hidden behind ${state.cover}.`);
});

/**
 * Walk the page with the Tab key, up to the given number of stops, and
 * assert that every element reached shows a focus indicator (2.4.7) and is
 * not hidden behind other content (2.4.11). The walk ends early when the
 * focus comes back to the start.
 *
 * Example #1: Then every element I reach with the Tab key should show a focus indicator
 * Example #2: Then every element I reach with the Tab key in 30 stops should show a focus indicator
 * Example #3: Given I am on "/faqs"
 *               Then every element I reach with the Tab key should show a focus indicator
 * Example #4: Given I am on "/contact"
 *               Then every element I reach with the Tab key in 20 stops should show a focus indicator
 * Example #5: Given I am on "/ar"
 *               Then every element I reach with the Tab key should show a focus indicator
 */
Then(/^every element I reach with the Tab key(?: in (\d+) stops)? should show a focus indicator$/, async function (stops) {
  const max = Number(stops || 60);
  const problems = [];
  let first = null;
  for (let i = 0; i < max; i += 1) {
    await this.page.keyboard.press('Tab');
    const state = await focusState(this.page);
    if (!state) continue;
    if (first === state.what && i > 0) break;
    if (first === null) first = state.what;
    if (!state.indicator) problems.push(`${state.what}: no focus indicator`);
    else if (state.obscured) problems.push(`${state.what}: hidden behind ${state.cover}`);
  }
  assert.deepStrictEqual(problems, [], `On ${this.page.url()}:\n  ${problems.join('\n  ')}`);
});

/**
 * Assert every visible link, button and form control is at least the given
 * size in CSS pixels. 44 is the enhanced target size of WCAG 2.5.5 (AAA);
 * WCAG 2.2 AA (2.5.8) asks for 24 or enough space around, and the axe audit
 * checks that. Links inside a sentence are exempt in both, and left out.
 *
 * Example #1: Then every interactive target should be at least 44 by 44 pixels
 * Example #2: Then every interactive target should be at least 24 by 24 pixels
 * Example #3: Given I am on "/faqs"
 *               Then every interactive target should be at least 44 by 44 pixels
 * Example #4: Given I am on "/ar"
 *               Then every interactive target should be at least 44 by 44 pixels
 * Example #5: Given I am on "/contact"
 *               Then every interactive target should be at least 24 by 24 pixels
 */
Then(/^every interactive target should be at least (\d+) by (\d+) pixels$/, async function (w, h) {
  const small = await this.page.evaluate(([minW, minH]) => {
    const inSentence = (el) => {
      if (el.tagName !== 'A') return false;
      const block = el.closest('p, li, td, dd, blockquote, figcaption');
      if (!block) return false;
      const text = block.textContent.replace(/\s+/g, ' ').trim();
      const own = el.textContent.replace(/\s+/g, ' ').trim();
      return text.length > own.length + 20;
    };
    const out = [];
    for (const el of document.querySelectorAll('a[href], button, input:not([type=hidden]), select, textarea, [role=button], [tabindex]:not([tabindex="-1"])')) {
      const cs = getComputedStyle(el);
      if (cs.visibility === 'hidden' || cs.display === 'none') continue;
      const r = el.getBoundingClientRect();
      if (!r.width || !r.height) continue;
      if (el.closest('.visually-hidden, .sr-only') && !el.matches(':focus')) continue;
      if (inSentence(el)) continue;
      if (r.width < minW || r.height < minH) {
        out.push(`<${el.tagName.toLowerCase()}> "${(el.textContent || el.getAttribute('aria-label') || el.getAttribute('href') || '').trim().slice(0, 30)}" ${Math.round(r.width)}x${Math.round(r.height)}`);
      }
    }
    return out;
  }, [Number(w), Number(h)]);
  assert.deepStrictEqual(small, [], `${small.length} targets are smaller than ${w}x${h} px on ${this.page.url()}:\n  ${small.slice(0, 20).join('\n  ')}`);
});

/**
 * Assert a video that plays by itself has stopped within the given number of
 * seconds of the page opening (WCAG 2.2.2: moving content that starts by
 * itself and lasts more than five seconds needs a way to pause it, unless it
 * stops by itself within five seconds).
 *
 * Example #1: Then the video "video" should be still within 6 seconds
 * Example #2: Then the video ".vmh-background video" should be still within 6 seconds
 * Example #3: Given I am on "/episodes"
 *               Then the video ".vmh-background video" should be still within 6 seconds
 * Example #4: Given I am on "/ar/episodes"
 *               Then the video "header video" should be still within 10 seconds
 * Example #5: Then the video "main video[autoplay]" should be still within 6 seconds
 */
Then(/^the video "([^"]*)" should be still within (\d+) seconds?$/, async function (nameOrSelector, seconds) {
  const selector = selectorOf(this, nameOrSelector);
  const video = this.page.locator(selector).first();
  await video.waitFor({ state: 'attached' });
  const ms = Number(seconds) * 1000;
  try {
    await this.page.waitForFunction((sel) => {
      const v = document.querySelector(sel);
      return !!v && (v.paused || v.ended);
    }, selector, { timeout: ms });
  }
  catch (error) {
    const t = await video.evaluate((v) => v.currentTime.toFixed(1));
    assert.fail(`The video "${nameOrSelector}" still plays after ${seconds} seconds (at ${t} s).`);
  }
  // Still, and it stays still.
  await this.page.waitForTimeout(1500);
  const playing = await video.evaluate((v) => !v.paused && !v.ended);
  assert.ok(!playing, `The video "${nameOrSelector}" stopped, then played again.`);
});

/**
 * Assert the page reflows at the given width (WCAG 1.4.10: at 320 CSS px,
 * the width of 1280 px at 400 % zoom, nothing is cut off and nothing needs
 * scrolling sideways). The page opens again at that width with reduced
 * motion, so the blocks that animate in are in place, and every visible
 * text, picture and control is checked against the right edge, leaving out
 * code blocks and tables that scroll on their own, hidden decoration, and
 * fixed layers.
 *
 * Example #1: Then the page should reflow at 320 pixels wide
 * Example #2: Given I am on "/blog"
 *               Then the page should reflow at 320 pixels wide
 * Example #3: Given I am on "/ar/episodes"
 *               Then the page should reflow at 320 pixels wide
 * Example #4: Given I am on "/curriculum-vitae"
 *               Then the page should reflow at 320 pixels wide
 * Example #5: Then the page should reflow at 360 pixels wide
 */
Then(/^the page should reflow at (\d+) pixels wide$/, async function (width) {
  const before = this.page.viewportSize();
  await this.page.emulateMedia({ reducedMotion: 'reduce' });
  await this.page.setViewportSize({ width: Number(width), height: 640 });
  try {
    await this.page.reload({ waitUntil: 'load' });
    const cut = await this.page.evaluate(() => {
      const W = document.documentElement.clientWidth;
      const skip = (e) => {
        for (let a = e; a && a !== document.body; a = a.parentElement) {
          const cs = getComputedStyle(a);
          if (cs.position === 'fixed' || a.getAttribute('aria-hidden') === 'true') return true;
          if (a !== e && /(auto|scroll)/.test(cs.overflowX)) return true;
          if (a.matches('pre, table, iframe, .visually-hidden, .sr-only')) return true;
          // Text moved out of sight on purpose for an icon (text-indent: -9999px).
          if (Math.abs(parseFloat(cs.textIndent)) > 999) return true;
        }
        return false;
      };
      // What a visitor sees: the text itself (its own text, measured with a
      // range), and pictures and controls; not the boxes around them, whose
      // padding may pass the edge with nothing in it.
      const media = 'img, svg, video, canvas, input, select, textarea, button';
      const out = [];
      for (const e of document.querySelectorAll('body *')) {
        if (getComputedStyle(e).visibility === 'hidden') continue;
        let right = 0;
        if (e.matches(media)) {
          const r = e.getBoundingClientRect();
          if (r.width && r.height) right = r.right;
        }
        else {
          for (const n of e.childNodes) {
            if (n.nodeType !== Node.TEXT_NODE || !n.textContent.trim()) continue;
            const range = document.createRange();
            range.selectNodeContents(n);
            for (const r of range.getClientRects()) right = Math.max(right, r.width ? r.right : 0);
          }
        }
        if (right <= W + 1 || skip(e)) continue;
        out.push(`<${e.tagName.toLowerCase()} class="${String(e.className).trim().split(/\s+/).slice(0, 3).join(' ')}"> "${(e.textContent || e.getAttribute('alt') || '').trim().slice(0, 30)}" ends at ${Math.round(right)} px`);
      }
      return out.slice(0, 10);
    });
    assert.deepStrictEqual(cut, [], `At ${width} px, ${this.page.url()} cuts off:\n  ${cut.join('\n  ')}`);
  }
  finally {
    await this.page.emulateMedia({ reducedMotion: null });
    if (before) await this.page.setViewportSize(before);
  }
});
