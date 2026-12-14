# Documentation screenshots

From the repository root on macOS with Command Line Tools installed, run the following command to refresh `docs/images/`.

```sh
bash docs/screenshots/render.sh
```

To preview the output without changing any tracked images, pass a different directory.

```sh
preview_dir="$(mktemp -d)"
bash docs/screenshots/render.sh "$preview_dir"
printf '%s\n' "$preview_dir"
```

The script writes English and Simplified Chinese JPEGs and extracts `app-icon.png` from `Assets/ClipShelf.icns`. Each language runs in its own process so dates and labels use the same locale. The script removes its temporary build directory on exit.

## How it stays in the background

Compilation and rendering run at low priority. The helper uses the real SwiftUI views with a separate entry point, prohibits app activation, and draws hidden windows into bitmaps. It never captures the desktop, takes focus, launches or quits the installed app, or registers global shortcuts.

The helper uses a private pasteboard, temporary preferences and history, and synthetic content. It does not read or change the system clipboard. Link previews stay off. The Safari example passes a bundle identifier directly to the model without opening Safari.

## What to check

- In both languages, check the light and dark shelf, search filters, pinyin, colors, collections, quick paste, the sequential queue, and settings.
- The Kyoto example uses the same guide twice. The helper checks that Nearby Copies selects the later occurrence and that opening the shelf for Safari selects Travel. The transform menu should offer to remove tracking parameters.
- On-device OCR indexes the sample image. The renderer checks for search highlights and waits for Live Text analysis before saving the preview.

These images demonstrate the views. They do not test system shortcuts or pasting into another app.
