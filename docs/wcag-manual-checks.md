# WCAG 2.2 AA: what a person checks

axe, in `npm test` and in the accessibility sweep, finds the failures a machine can prove: names, contrast, landmarks, frames, target size, and so on. It finds about a third of WCAG's failures. The criteria below need a person, or need one alongside the tests. Check them on a change of the theme, of a template or of a content type, and once a year.

How: Firefox or Chrome at 1366 px and at 390 px (the device toolbar), the keyboard alone, and a screen reader (NVDA on Windows, VoiceOver on macOS or iOS, TalkBack on Android). The pages: the ones of `paths` in `accessibility-aa.feature`, in English and Arabic.

| Criterion | Level | What to check on natshah.com | Covered by the suite in part |
| --- | --- | --- | --- |
| 1.1.1 Non-text content | A | The alternative text says what the picture says, not only that it is there (an art post's picture, a post's cover). Decorative pictures have `alt=""`. | `image-alt`, `role-img-alt`, `svg-img-alt` (present, not right) |
| 1.2.1 Audio-only and video-only | A | A video with no sound (a screen recording with no voice) has a text that says what it shows. | No |
| 1.2.2 Captions (prerecorded) | A | Each video with speech has captions written or checked by a person; YouTube's automatic captions are not enough. The list of videos and their captions is in the report of the 2026-12-11 audit. | No |
| 1.2.3 / 1.2.5 Audio description | A / AA | What the video shows and the speech does not say is described (in the speech, in the text of the episode, or in a described version). | No |
| 1.2.4 Captions (live) | AA | Not applicable: no live video on the site. | No |
| 1.3.1 Info and relationships | A | Headings in order and not used for size; lists are lists; tables of data have headers. | `heading-order` (best practice), `list`, `listitem`, `th-has-data-cells` |
| 1.3.2 Meaningful sequence | A | The reading order of a screen reader matches the page, in left-to-right and right-to-left languages. | No |
| 1.3.3 Sensory characteristics | A | No instruction says only "click the green button" or "on the right". | No |
| 1.3.4 Orientation | AA | The site works in portrait and landscape on a phone. | No |
| 1.3.5 Identify input purpose | AA | The contact form's name and email fields carry `autocomplete`. | `autocomplete-valid` (valid if present) |
| 1.4.1 Use of colour | A | No meaning by colour only. Links in text are underlined. | `link-in-text-block` |
| 1.4.2 Audio control | A | No sound plays by itself. | No |
| 1.4.3 Contrast (minimum) | AA | Text over pictures (the hero, the cards) when the picture changes. | `color-contrast` (not over pictures) |
| 1.4.4 Resize text | AA | At 200 % zoom nothing is cut or covered. | `meta-viewport` |
| 1.4.5 Images of text | AA | No text in pictures where the text could be text (art posts are the exception: the picture is the work). | No |
| 1.4.10 Reflow | AA | At 320 px wide (1280 px at 400 %) no sideways scrolling, except code blocks and tables, which scroll on their own and take the focus. | `scrollable-region-focusable` |
| 1.4.11 Non-text contrast | AA | The borders of the fields, the focus ring, the icons that mean something: 3:1. | No |
| 1.4.12 Text spacing | AA | With the text spacing bookmarklet nothing is cut. | `avoid-inline-spacing` |
| 1.4.13 Content on hover or focus | AA | The menu's dropdowns and the tooltips stay while the pointer is on them and close with Escape. | No |
| 2.1.1 Keyboard | A | Everything works with the keyboard: menu, language switcher, FAQ answers, the contact form, the video players. | `keyboard.feature` (menu, skip link, Tab walk) |
| 2.1.2 No keyboard trap | A | Tab gets in and out of every frame (videos, previews). | `keyboard.feature` (Tab walk ends) |
| 2.1.4 Character key shortcuts | A | Not applicable: the site has no one-key shortcuts. | No |
| 2.2.1 Timing adjustable / 2.2.2 Pause, stop, hide | A | The hero slider, if it moves by itself, has a pause. | No |
| 2.3.1 Three flashes | A | No video or picture flashes more than three times a second. | No |
| 2.4.1 Bypass blocks | A | The skip link. | `keyboard.feature`, `bypass` |
| 2.4.2 Page titled | A | Each page's title says what the page is. | `document-title` (present) |
| 2.4.3 Focus order | A | The Tab order follows the page, in both directions of text. | `keyboard.feature` (in part) |
| 2.4.4 Link purpose (in context) | A | "Read more" links say what they lead to, with the sentence or the card around them. | `link-name` (present) |
| 2.4.5 Multiple ways | AA | The menu, the sitemap, the language switcher, and the search where there is one. | No |
| 2.4.6 Headings and labels | AA | Headings and labels say what follows. | `empty-heading`, `label` |
| 2.4.7 Focus visible | AA | The focus shows on every element, on light and dark parts of the page. | `keyboard.feature` |
| 2.4.11 Focus not obscured (minimum) | AA | The sticky header never covers the focused element. | `keyboard.feature` |
| 2.5.1 Pointer gestures / 2.5.2 Pointer cancellation | A | No swipe-only or path gesture (sliders have buttons); actions run on release. | No |
| 2.5.3 Label in name | A | The visible words of a button are in its name ("Menu"). | `label-content-name-mismatch` (experimental in axe), `keyboard.feature` |
| 2.5.4 Motion actuation | A | Not applicable. | No |
| 2.5.7 Dragging movements | AA | Not applicable: nothing is dragged. | No |
| 2.5.8 Target size (minimum) | AA | Targets at least 24 by 24 px or spaced. | `target-size` |
| 3.1.1 / 3.1.2 Language of page and parts | A / AA | `lang` on the page in all 76 languages; a phrase in another language carries its own `lang` (the badge is `lang="en"`). | `html-has-lang`, `html-lang-valid`, `valid-lang` |
| 3.2.1 / 3.2.2 On focus / on input | A | Focus or a choice changes nothing by itself; the language switcher moves to the page only when a language is chosen. | No |
| 3.2.3 / 3.2.4 Consistent navigation and identification | AA | Menu, footer and icons the same on every page. | No |
| 3.2.6 Consistent help | A | The contact link in the same place on every page. | No |
| 3.3.1 / 3.3.3 Error identification and suggestion | A / AA | The contact form says which field is wrong and how to fix it. | `contact.feature` (the browser's own check) |
| 3.3.2 Labels or instructions | A | Each field has a label; the required ones say so. | `label` |
| 3.3.4 Error prevention | AA | Not applicable: no legal, money or data commitment. | No |
| 3.3.7 Redundant entry | A | Not applicable: no form of more than one step. | No |
| 3.3.8 Accessible authentication | AA | Not applicable to a visitor; the login page lets a password manager fill it. | No |
| 4.1.2 Name, role, value | A | The screen reader says the menu button's state (expanded or not), the FAQ's state. | `aria-*`, `button-name`, `frame-title` |
| 4.1.3 Status messages | AA | The contact form's message after sending is announced. | No |
