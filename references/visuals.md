# Visuals for an OSS README

## What to show, in order of value

1. **The outcome in the real world.** A photo or screenshot of the project doing its job with
   real content: the AR label on the real object, the generated report, the deployed site.
2. **The main workflow screens** of the *same* example, 2–3 of them.
3. A diagram, only if the architecture is the selling point.

Use one real example throughout. If the only content available is demo fixtures, ask the user
whether they have a real project or photos before capturing placeholders.

## Capturing web UI with Playwright

Use the project's own Playwright install if there is one (`@playwright/test`). Otherwise use
`npx -y playwright@latest`, after `npx playwright install chromium`. Put scratch scripts in
`/tmp`, not in the repo.

Load Playwright from the project from a script outside it:

```js
import { createRequire } from 'node:module';
const require = createRequire('/abs/path/to/repo/package.json');
const { chromium } = require('@playwright/test');
```

**Desktop**: 1280×800 at 2× gives sharp 2560×1600 PNGs:

```js
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 }, deviceScaleFactor: 2 });
const page = await ctx.newPage();
await page.goto(url);
await page.waitForTimeout(1500);                       // let fonts/WebGL settle
await page.screenshot({ path: 'out/home.png' });
await page.screenshot({ path: 'out/tall.png', fullPage: true }); // when content is taller than the viewport
```

**Phone**: use 390×844 at 3×, `isMobile` and `hasTouch`. Scale the result down to about 780 px
wide before committing:

```js
const phone = await browser.newContext({
  viewport: { width: 390, height: 844 }, deviceScaleFactor: 3, isMobile: true, hasTouch: true,
});
```

**WebGL/3D pages**: launch with `args: ['--use-angle=metal', '--enable-gpu']` on macOS, or the
canvas may render blank.

**Production pages that count views or analytics**: block those requests so captures don't
inflate the owner's numbers:

```js
await ctx.route('**/rest/v1/rpc/record_view*', (r) => r.abort());
```

**Pages behind sign-in.** Never ask the user for a password. Instead:

1. Open a *headed* browser on the login page.
2. Tell the user to sign in in that window.
3. Wait for the redirect, then capture.

```js
const browser = await chromium.launch({ headless: false });
const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 }, deviceScaleFactor: 2 });
const page = await ctx.newPage();
await page.goto('https://app.example/login?next=%2Fdashboard%2F123');
await page.bringToFront();
await page.waitForURL(/\/dashboard\/123$/, { timeout: 15 * 60_000 });
// ...capture everything you need in this one session...
await ctx.close();  // ephemeral context: the cookies are gone
```

Run the script in the background and tell the user a browser window is waiting. Plan *all*
shots for that session up front, including full-page variants, so the user only signs in
once. Don't call the app's sign-out: many auth libraries sign out every session by default,
including the user's own browser and phone. Only switch tabs and select items; never edit the
user's data.

Some embedded preview browsers cap their snapshots at about 1280×800 and compress them.
Check the pixel size with `file out.png` before relying on a snapshot.

## Photos supplied by the user

```bash
file photo.jpg                                              # dimensions, JFIF vs EXIF
LC_ALL=C grep -c -a -E "Exif|GPS" photo.jpg                 # 0 means no EXIF block
mdls -name kMDItemLatitude -name kMDItemAcquisitionModel photo.jpg   # macOS
exiftool -all= -overwrite_original photo.jpg                # strip, if exiftool is installed
sips -s format jpeg --deleteProperty all photo.jpg          # macOS fallback (re-encodes)
```

Also look at the background for faces, screens, addresses and documents. Rename to something
descriptive (`ar-skull-front.jpg`) and move into `docs/images/`. If the user dropped the file
in the repo root of another checkout, *move* it rather than copy it.

## Sizing

- PNG screenshots: 150–450 KB each is fine. JPEG photos: about 100–300 KB at roughly 1000 px.
- Downscale with `ffmpeg -i in.png -vf "scale=780:-1:flags=lanczos" out.png`.
- Don't commit GIFs unless asked. If one is requested, keep it under about 3 MB:
  `fps=10,scale=960:-1,palettegen/paletteuse`.

## Layout on GitHub

A Markdown table renders large images at their natural width and scrolls sideways. Instead,
use a `<p>` with images of a fixed height, each wrapped in a link to the full-size file:

```html
<p>
  <a href="docs/images/a.png"><img src="docs/images/a.png" alt="…what it shows…" height="190"></a>
  <a href="docs/images/b.png"><img src="docs/images/b.png" alt="…" height="190"></a>
  <a href="docs/images/c.png"><img src="docs/images/c.png" alt="…" height="190"></a>
</p>

_Left to right: … (one caption for the row)._
```

The README column is about 740 px wide. Keep the sum of the image widths at the chosen height
(width = height × aspect) under that, so the row doesn't wrap on desktop. A hero row of two
photos can use `height="360"`.

Alt text should describe what the image shows, not repeat the file name.
