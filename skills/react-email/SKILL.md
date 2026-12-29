---
name: react-email
description: React Email 6 recipes. Use when writing or reviewing an email template, a `render()` call, or the code that sends one, in a repo with `react-email` or `@react-email/*` in `package.json`. Not MJML, not jsx-email.
user-invocable: false
---

**An email renders once, on the server, into a client you don't control — and React Email's own Tailwind decides what reaches it.** Its `<Tailwind>` is a second Tailwind that compiles at render time against the `config` prop and nothing else; a class it can't resolve stays in the markup as a bare `class=` that no inbox will ever style, and nothing fails. The preview server is the one place that hides the rest: it serves `static/`, and what it draws is the HTML part; the plain-text part your recipients' clients may fall back to sits only in its code panel's `md` tab. So check the output of `render()`, not the preview.

Reproduced on **`react-email@6.11.23`** (`@react-email/render@2.3.2`) with `react@19.3.1` and `resend@6.51.2`, 2026-12-25; the preview server's behaviour on `@react-email/ui@6.11.1`, 2026-10-10. Re-verify after a minor bump.

## Import from `react-email`
Components, `render`, `pixelBasedPreset` and `toPlainText` all export from **`react-email`**. **`@react-email/components`** — what most examples online, and older Context7 snippets, import from — is deprecated on npm at 1.0.12. In a repo still on it, keep its imports consistent within a file and move a file whole.

## `render()` is async
```tsx
const html = render(<Welcome name="Ann" />)   // Promise
`${html}`                                     // "[object Promise]"
```
Typed code catches it at a `string` parameter. Untyped code catches it nowhere: a nodemailer `html:` or a template literal sends the literal text `[object Promise]`. **`await` every `render()`.**

## Tailwind here is not the app's Tailwind
| you write | what ships |
|---|---|
| `<Tailwind>` with no preset, `text-base p-4` | `font-size:1rem;padding:1rem`. Client support for `rem` is uneven (caniemail.com → `rem`). **`config={{ presets: [pixelBasedPreset] }}`** gives `16px`/`16px` |
| `bg-brand` defined in the app's `@theme` or `tailwind.config` | `class="bg-brand"` with **no style at all**. With `text-white` beside it, you get white text on white. The email's Tailwind never reads the app's CSS |
| `` className={`text-${c}-500`} `` | **works**: classes are resolved from the rendered string at render time. The app-side scan that drops this belongs to the `tailwind` skill and doesn't apply here |
| `sm:text-lg` with the preset | the `<style>` rule's sizes convert (`font-size:18px`), its breakpoint doesn't: `@media (min-width:40rem)`. With no `<Head />` inside `<Tailwind>`, `render()` throws instead |

**Brand values go into the email's `config` as literal values** (`theme.extend.colors.brand: '#007bff'`), from one module every template imports. The app's token file is CSS custom properties, and `var()` support in mail clients is too patchy to rely on (caniemail.com). Grep the output for `class="` after any theme change: a surviving class with no style beside it names an unresolved token.

## Every colour needs a `dark:` class beside it
The `dark:` rules ship in the template's `<style>` block marked `!important`, so they override the inlined light colour, but only on an element that carries a `dark:` class: a `style={{ color: '#111' }}` or `text-gray-900` with no `dark:` class beside it stays dark ink on the dark background. Set every colour with a class, and test that every coloured element has a `dark:` class beside its light one. The tint behind a code or an ID in a sentence is one of those colours (`ui-patterns` → `reference/text-and-icons.md`, *A value the reader must match exactly stands out in its sentence*).

## The plain-text part is a different document
```tsx
await render(<Order />, { plainText: true })
// <Preview>Your code is 123456</Preview>   → absent (Preview is data-skip-in-text)
// <Row><Column>Qty</Column><Column>Price</Column></Row>   → "Qty\nPrice" ("QtyPrice" before render 2.3)
// <Button href=…>Reset</Button><Link href=…>Help</Link>   → "Reset https://…?t=abcHelp https://…"
```
Anything that appears only in the preview, such as a code, is missing from the text part. Adjacent inline links run together with no separator, and a table row comes out as one line per cell, so a value lands on the line below its label. Where the text part matters, as with an OTP or an order total, the value belongs in the body, and two links side by side need a block element between them. Read the `plainText` output once for every template that has a table.

Who produces the text part depends on the provider:
- **Resend `react:`**: the SDK renders HTML only, and Resend's API derives the text part from that HTML when `text` is absent. That derivation is Resend's, not `plainText: true`'s.
- **Nodemailer, SES and the rest**: they send the parts you pass. Pass `text: await render(el, { plainText: true })` beside `html`, or there is no text part.

## `<Markdown>` does not sanitize
```tsx
<Markdown>{'Hi <img src=x onerror=…> [click](javascript:alert(1)) <a href="https://evil.test">bank</a>'}</Markdown>
// → the <img>, the javascript: href and the foreign <a> all ship verbatim
```
User-supplied text rendered through `<Markdown>`, such as a comment body in a notification, lets its author put arbitrary markup and links into mail sent from your domain. Mail clients strip scripts, not phishing links. Put user text in JSX children instead (`<Text>{body}</Text>`), where React escapes it (`<b>` ships as `&lt;b&gt;`), or sanitize it before it reaches `<Markdown>`.

## Look at the rendered email
The source can't show how far apart rows land: every `<Row>` is its own table, so its cells' top and bottom padding, a `<Text>`'s default margins and the line height add up. After any change to how an email looks, take these steps. They open a file you rendered, not the running app, so a seat told not to drive a browser to check its work still takes them:
1. Write the output of `render()` to an `.html` file outside the checkout, with real-length data, and open it in a browser at desktop width and at 375px (`local-browser`, or a headless browser from the shell). At 375px, check that `innerWidth` is 375 before measuring. React Email writes no viewport tag, so a mobile viewport lays the page out at about 980px, and a headless window stops at 500px: use `local-browser`'s `emulate` with `375x812x3` and no `mobile` flag, or, from the shell, a page holding the email in the `srcdoc` of an iframe 375px wide, with `innerWidth` and the gaps read inside the iframe. For an email built with something else, open the HTML it sends.
2. Take a screenshot at each width and look at it. Measure the gaps between rows and between groups in the open page, against `composition` → `reference/layout.md` → *The space around a group is larger than the space inside it*, with its limit on how far apart one group's rows sit, and count the cards (same file → *A screen's only card goes*). To close the rows up, put `m-0` (`style={{ margin: 0 }}` where there is no `<Tailwind>`) on each `<Text>` in them (its default margins and 24px line height put 14px rows 56px apart, baseline to baseline), then leave little or no padding above and below in each cell. Columns don't line up from one `<Row>` to the next by themselves, so give every `<Column>` but the last the same fixed width in every row: its longest text plus about 16px.
3. In the return, say which emails were seen and at which widths. When none could be opened, say the rendered email wasn't seen, and why. Reading the template doesn't stand in for it.

## No icon typed as a character
Gmail and Outlook strip inline SVG, so the icon library's component can't ship, and a typed `→` or `✓` is no substitute. Write the word, with a hosted PNG in `<Img>` beside it where the design wants the mark, its `alt` empty (`ui-patterns` → `reference/text-and-icons.md` → *An icon is drawn from the icon set, never typed as a character*). The text version leaves an `<Img>` out, `alt` included, so the word is always there.

## Every URL absolute, from the sending environment
The preview server serves `emails/static/` at `/static/`, so `<Img src="/static/logo.png">` looks right in `email dev` and is broken in every inbox. The `NODE_ENV === 'production' ? cdn : ''` base-URL pattern ships relative URLs from every non-production send: a staging signup, a local password reset to a real address. Read the origin from an opaque env var every sending environment sets (separate asset-origin and app-origin vars when `<Img>` hosts on a CDN different from `<Link>`/`<Button>`, with `email dev` supplying its own preview origin through the same env contract).

## Consult current docs (official sources first)
- **`https://react.email/docs/llms.txt`**: first-party. Its `llms-full.txt` carries the component catalog.
- **Resend's own agent skill**, `resend/react-email` → `skills/react-email/` (MIT): the component, styling, i18n, sending and editor reference. Its "ask the user first" step is written for a chat session. A seat takes brand values and the origin env-var name (and verified sender domain requirement, if `From` is needed) from the brief, reading the deployment origin exclusively from that env var, and reports a missing one as a gap.
- **Context7** (`/resend/react-email`), for version-sensitive API details.
- **caniemail.com**, for whether a CSS property reaches a given client.

## Not this skill's job
- **The provider**: domain verification, webhooks, suppression, rate limits. These belong to the provider's docs (`https://resend.com/docs/llms.txt` for Resend).
- **The queue or cron that sends**: the platform seat's.
- **App UI**: components mounted in the app are `react-ui-builder`'s, against the token file. An email template never mounts there.
- **The visual editor** (`@react-email/editor`): its own package, covered by upstream's `EDITOR.md`.
