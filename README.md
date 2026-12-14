<div align="center">

<img src="docs/images/app-icon.png" width="88" height="88" alt="">

# ClipShelf

**Clipboard history for Mac. Press ⇧⌘V to find text, links, images, and files. You can even search for words in screenshots.**

**English** · [简体中文](README.zh-CN.md)

macOS 14 or later · Local history · No account or subscription

[**Download for Apple silicon**](https://github.com/zxdposter/ClipShelf/releases/download/v0.16.0/ClipShelf-0.16.0-macOS-arm64.dmg) · [**Download for Intel**](https://github.com/zxdposter/ClipShelf/releases/download/v0.16.0/ClipShelf-0.16.0-macOS-x86_64.dmg) · [0.16.0 release notes and ZIP files](https://github.com/zxdposter/ClipShelf/releases/tag/v0.16.0)

</div>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/clipboard-dark-en.jpg">
  <img src="docs/images/clipboard-en.jpg" alt="ClipShelf showing a note, a color swatch, a travel guide, an image, and a saved reply">
</picture>

[Install](#install-and-update) · [Quick start](#quick-start) · [Transform and paste](#transform-and-paste) · [Nearby copies](#find-nearby-copies) · [Collections](#link-a-collection-to-an-app) · [Search](#search-and-preview) · [Shortcuts](#keyboard-shortcuts) · [Privacy and backups](#privacy-and-backups) · [Terminal commands](#terminal-commands)

## Install and update

**Homebrew** selects the build for your Mac and installs both terminal commands, `fcp` and `cpx`.

```sh
brew install --cask zxdposter/tap/clipshelf
```

Already using Homebrew? Quit ClipShelf and run `brew upgrade --cask zxdposter/tap/clipshelf` to update.

**For a manual install**, open the DMG for your Mac, drag ClipShelf to Applications, and launch it from there. If you downloaded a ZIP, extract it first. To switch to Homebrew later, quit ClipShelf and move the existing app out of Applications. Keep your history and settings in place.

<details>
<summary>If Homebrew asks for trust or macOS blocks the app</summary>

- If Homebrew asks for explicit trust, review the [cask](https://github.com/zxdposter/homebrew-tap/blob/main/Casks/clipshelf.rb), run `brew trust --cask zxdposter/tap/clipshelf`, then retry the install.
- ClipShelf uses a [project signing identity](signing/README.md) and has not been notarized by Apple. If macOS blocks the first launch, verify that you downloaded it from [GitHub Releases](https://github.com/zxdposter/ClipShelf/releases), then go to **System Settings → Privacy & Security → Open Anyway**.
- If macOS still reports a damaged app, download it again and verify the file. Only use the following command on a copy you trust. It removes the download quarantine attribute from this app and does not add Apple notarization.

```sh
xattr -dr com.apple.quarantine /Applications/ClipShelf.app
```

</details>

## Quick start

1. Launch ClipShelf. Copy two different pieces of text with **⌘C**.
2. Place the cursor where you want to paste and press **⇧⌘V**. The newest card is on the left. Press **→** to select the previous one.
3. Press **Space** to preview it and **Space** again to return. Press **Return** or double-click the card to paste.

**Prefer to press ⌘V yourself?** Choose **Settings → General → Paste Behavior → To the Clipboard**. For a single copy, press **⌘C** on a selected card.

Direct and sequential paste need macOS Accessibility access. Use **Settings → General → Allow Direct Paste…** to open System Settings, then enable ClipShelf under Accessibility (called Device Control and Data Access on some systems). Browsing, searching, and copying work without this permission.

## Paste templates (development build)

Choose **… → New Paste Template…** or right-click a text or link card and choose **Paste Template…**. Try this example.

```text
{{date}} {{time}} · {{Project}}
Progress: {{Update}}
Link: {{clipboard}}
```

The editor generates the date, time, and `{{uuid}}` when it opens. Fill in each named field once. For `{{clipboard}}`, click **Fill from Clipboard** and check the preview before copying or pasting. The editor skips concealed and transient items and ClipShelf credentials.

**Save as Card** keeps the placeholders. Saving in a regular collection also pins the template. Right-click the saved card and choose **Paste Template…** to fill it in again. Pressing Return on the card still pastes the original text.

## Transform and paste

Sharing a travel guide? Keep the page for day two and drop the email tracking parameter. Select the link, press **⌘K**, choose **Remove Tracking Parameters**, and press Return.

| Step | Link |
| --- | --- |
| Original card | `https://example.com/kyoto?day=2&utm_source=mail` |
| Pasted result | `https://example.com/kyoto?day=2` |

![The link transformation menu with Remove Tracking Parameters selected](docs/images/transform-en.jpg)

You can also right-click a card and choose **Transform and Paste…**. Type to filter actions, choose with **↑ ↓**, press **Return** to apply, or **Esc** to cancel. Your paste destination setting applies. The original card stays intact.

| Card | Available actions |
| --- | --- |
| Text | Change case, trim whitespace, remove line breaks, sort or deduplicate lines, format or minify JSON, encode or decode URL text and Base64 |
| Link | Remove `utm_*`, `fbclid`, `gclid`, and `msclkid` parameters, extract the domain, create a Markdown link, URL encode or decode |
| Image | Extract text, convert to PNG or JPEG, compress as JPEG |
| Files and folders | Get the full path, file name, or parent folder. These actions also work for images with a source path |
| Color | Convert to RGB, HSL, or HEX |

## Find nearby copies

Remember the guide but forgot where to meet? Right-click the guide and choose **Show Nearby Copies**. Even from a filtered search or collection, you can see what you copied around that time across your full history.

![The meeting point sits between two copies of the same Kyoto guide, followed by an itinerary and café hours](docs/images/nearby-copies-en.jpg)

- The view starts at the card’s latest copy. Use **← →** to browse neighboring entries. The top-right arrows jump between copies of the original card.
- Press **Space** to preview, **Return** to paste, or **Esc** to return to your search or collection.

Identical copies share one card in the main history. Each repeat records its time and source app. All occurrences show the current card content. Pasting from the shelf adds no new occurrence. For duplicates merged by older versions, only the previously saved timestamp is available.

## Link a collection to an app

Drag the guide, itinerary, and meeting point onto **＋ Collections** and name the collection “Travel”. Open ClipShelf from Safari with **⇧⌘V**, right-click the Travel tab, and choose **Link to Safari**. Next time you open the shelf from Safari, your trip details are ready.

![The Travel tab is selected and marked with a link icon when the shelf opens from Safari](docs/images/linked-collection-en.jpg)

Each app can link to one collection. Multiple apps can share a collection. Right-click the tab with the link icon to unlink it. Other apps use your last manual selection.

**Where you delete matters.** Deleting from a collection removes the card from that collection only. Deleting from **All History** also removes it from every collection. Press **⌘Z** to undo either action.

<details>
<summary>Select and organize several cards</summary>

**⌘-click** to add or remove individual cards, or **Shift-click** to select a range. Drag the selection onto an existing collection or onto **＋ Collections** to create a new one with those cards.

![An image and a note selected together in the Ideas collection](docs/images/collections-en.jpg)

</details>

## Smart collections (development build)

Choose **… → New Smart Collection…**. Select Link, click **Choose Source Apps…**, select Safari and Google Chrome, then click **Done**. Enter `github.com` as the content filter and choose the last seven days. Links copied in either app appear when they also match the content and time filters.

Search by app name, pinyin, or bundle ID. For apps missing from the list, enter names or bundle IDs in the field at the bottom. **Any Source** clears the source filter. Click **Save** to apply the rule.

Right-click the ✨ tab to edit rules or link an app. Smart collections filter history automatically. You cannot drag cards into them or delete cards from them. Matching cards still expire unless pinned to a regular collection.

## Search and preview

Start typing with the shelf open, or press **⌘F**. Search content, saved titles, source apps, and English or Chinese text inside images. To find `中文`, try `zhongwen` or `zw`.

Press **Return** in the search field to move to the results. Select a card and press **Return** again to paste. If an app suggestion is highlighted, the first press accepts that filter.

![On-device OCR highlights the matching Chinese words inside an image card](docs/images/image-search-en.jpg)

Press **⌘R** to give a card a name you can search for later. Use **⌘E** to edit text, rotate an image, or remove its background.

<details>
<summary>Narrow results by pinyin, source app, or card type</summary>

![Searching for 中文 with the full pinyin zhongwen](docs/images/search-pinyin-en.jpg)

![Searching for 中文 with the initials zw](docs/images/search-initials-en.jpg)

Use **↑ ↓** to select a source suggestion or choose multiple apps from the filter menu. Combine them with keywords and a card type. When the app labels collapse into a count, hover to see the list or click to remove individual apps.

![Selected source apps collapsed into a count](docs/images/source-filters-en.jpg)

</details>

<details>
<summary>Copy text from a picture, locate a file, or open a page</summary>

- **Images** are indexed on-device in the background, including pictures already in history. On Macs with Live Text, press Space and select text in the preview. Use **⌘C** to copy it or **⌘A** to select all recognized text. To extract all text from an image card, use **⌘K**.
- **Files, folders, and image files** with an original path show it in the preview. Copy the path or click **Show in Finder**.
- **Links** open with Space in a temporary web session with scrolling and back/forward navigation. This contacts the website without sharing your browser’s signed-in session.

In the development build, the preview follows the image’s aspect ratio. Large images scale to fit the space above the shelf.

<img src="docs/images/image-preview-en.jpg" width="820" alt="Matching text highlighted in the enlarged image preview">

</details>

<details>
<summary>Preview colors and copy color codes</summary>

Copy a standalone six-digit HEX value such as `#3B82F6` to get a swatch. Filter by Color and press Space to enlarge it. Select and copy the HEX, RGB, HSL, or HSB code in the preview. Pasting the card directly preserves the original text.

![Color filter showing a range of light and dark swatches](docs/images/color-cards-en.jpg)

<img src="docs/images/color-preview-en.jpg" width="660" alt="Selectable HEX, RGB, HSL, and HSB codes">

</details>

## Work with multiple cards

| Goal | How |
| --- | --- |
| Paste a particular card | Hold **⌘** alone to reveal numbers and timestamps, then press **⌘1–9** |
| Combine text | Select several text cards and press **Return**. ClipShelf joins them in shelf order with a line break between cards |
| Customize a merge (development build) | Select text, link, or color cards and right-click **Merge and Paste…**. Drag to reorder, reverse the list, remove duplicate items or blank lines, and choose a separator, Markdown list, numbered list, or JSON array. Preview, then copy, paste, or save as a card |
| Fill a form one field at a time | With the shelf closed, press **⇧⌘C** and copy each value. In the destination app, press **⌘V** once per field. Press **⇧⌘C** again to finish |
| Queue existing cards | Select several cards and choose **… → Sequential Paste**. Reverse the queue or remove individual items as needed |

<details>
<summary>See quick paste numbers and the sequential paste queue</summary>

Numbering starts with the leftmost card that is more than half visible. Turn off **Number from Visible Cards** in **Settings → Keyboard Shortcuts** to start at the first card in the list.

![Numbers and timestamps on visible cards while holding Command](docs/images/quick-paste-en.jpg)

<img src="docs/images/sequential-paste-en.jpg" width="360" alt="Sequential paste queue with reverse and remove controls">

</details>

## Keyboard shortcuts

| Default shortcut | Action |
| --- | --- |
| **⇧⌘V** / **⇧⌘C** | Toggle the shelf / start or stop sequential paste |
| **⌘F** or start typing | Search |
| **← →** or **⇧Tab / Tab** | Previous / next card |
| **⌘-click** / **Shift-click** / **⌘A** | Toggle a card / select a range / select all in this view |
| **Space** | Open or close a preview |
| **Return** / **⇧Return** | Paste / paste as plain text |
| **⌘K** / **⌘C** | Transform and paste / copy only |
| **⌘1–9** | Quick paste |
| **⌘E** / **⌘R** | Edit the content / rename the card |
| **Delete** / **⌘Z** | Delete or remove from a collection / undo |
| **⇧⌘N** / **⌘← ⌘→** | Create a collection / switch collections |
| **⌥⌘N** / **⌘T** | New smart collection / open paste template (development build) |
| **⇧⌘M** / **⇧⌘K** | Merge selected cards / show nearby copies (development build) |
| **⌘,** / **Esc** | Open settings / go back or hide the shelf |

<details>
<summary>Customize shortcuts, appearance, and startup</summary>

In **Settings → Keyboard Shortcuts**, change the shortcuts for opening the shelf, sequential paste, and switching collections. You can also change the modifiers for quick paste and plain text.

The development build also lets you remap shelf shortcuts for search, creating collections, templates, merging, transforms, nearby copies, editing, and renaming. Click × to disable an individual shortcut.

<img src="docs/images/settings-shortcuts-en.jpg" width="720" alt="Keyboard shortcuts and paste modifiers">

Use **Settings → General** to choose English or Chinese, open at login, play sounds, or tint card backgrounds. The appearance button beside **…** cycles between System, Light, and Dark.

<img src="docs/images/settings-en.jpg" width="720" alt="Language, appearance, paste behavior, and history retention settings">

</details>

## Privacy and backups

- **Capture** — Choose **… → Pause Capture** to stop recording temporarily. Exclude apps in **Settings → Privacy**. ClipShelf skips content marked confidential or transient by default. Some apps omit these markers, so consider excluding password managers.
- **Network and screen sharing** — History and image text recognition stay on your Mac. **Generate Link Previews** is off by default. Enabling it contacts websites and may affect one-time links. You can turn off **Show During Screen Sharing**. Results depend on macOS and the capture tool.
- **Retention** — The default is one month. In **Settings → General**, choose one day, week, month, year, or forever. Cards pinned to regular collections do not expire. Smart collections follow the same retention period as history. Each retained card keeps its latest occurrence. Older repeats follow the retention period. There is no item count, per-item size, or total storage limit.
- **AI tools** — MCP is off by default. Enable it in **Settings → Intelligence** to authorize read-only access to saved text and collections. Keep the connection configuration private. Its credential allows reconnection until revoked. See the [MCP guide](docs/MCP.md).

**Before backing up or moving your history, quit ClipShelf and copy the entire directory.**

```text
~/Library/Application Support/ClipShelf/
```

`history.plist` is the database. Large originals live in `history.plist.data`, so copying just the database leaves them behind. When upgrading from a version before 0.14.0, allow extra disk space for migration. Older versions cannot read the upgraded database. Keep your pre-upgrade backup.

## Terminal commands

Homebrew installs both commands automatically. They work without the app running and leave the original files unchanged.

| Command | Purpose | Example |
| --- | --- | --- |
| `fcp [--] FILE...` | Copy file or folder references, then press **⌘V** in Finder. Keep the originals accessible until you paste | `fcp "./Design notes.png" ./assets` |
| `cpx [--] FILE` | Copy one text file in full, preserving line breaks, then press **⌘V** in an editor | `cpx "./Meeting notes.md"` |

`cpx` detects the text encoding automatically and accepts one file at a time. Use `fcp -- -filename.txt` or `cpx -- -filename.txt` for paths starting with a dash. Invalid paths and text read failures leave the clipboard untouched and return a nonzero exit status. Run `fcp --help` or `cpx --help` for usage.

<details>
<summary>Set up the commands after a manual install</summary>

Check that ClipShelf is in Applications and that the destination paths do not already contain commands with these names.

```sh
mkdir -p "$HOME/.local/bin"
ln -s /Applications/ClipShelf.app/Contents/MacOS/fcp "$HOME/.local/bin/fcp"
ln -s /Applications/ClipShelf.app/Contents/MacOS/cpx "$HOME/.local/bin/cpx"
```

If `~/.local/bin` is missing from `PATH`, add `export PATH="$HOME/.local/bin:$PATH"` to `~/.zshrc` and open a new terminal window. Update the links if you move the app.

</details>

## Build from source

Install the macOS Command Line Tools. From the repository root, run `swift build` to compile and `swift test --no-parallel` to run the tests serially. If the toolchain cannot find `TestingMacros`, see the `-plugin-path` example in the [validation notes](VALIDATION.md).

Release packaging requires the [project signing identity](signing/README.md). The public certificate in this repository cannot sign a build on its own.

```sh
./build.sh dist
lipo -archs dist/ClipShelf.app/Contents/MacOS/ClipShelf
```

The default output is a signed Universal app at `dist/ClipShelf.app`. For a single architecture, use `./build.sh dist arm64` or `./build.sh dist x86_64`. Intel builds are cross-compiled and signature-checked. Testing on Intel hardware is still pending.

The [offscreen renderer](docs/screenshots/README.md) uses isolated sample data for every screenshot. It never captures the desktop or reads the system clipboard.
