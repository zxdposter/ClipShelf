#!/bin/bash
set -euo pipefail
project_dir="$(cd "$(dirname "$0")/../.." && pwd)"
output_dir="${1:-$project_dir/docs/images}"
work_dir="$(mktemp -d /private/tmp/clipshelf-readme-render.XXXXXX)"
trap 'rm -rf "$work_dir"' EXIT
sources=()
for source in "$project_dir"/Sources/ClipShelf/*.swift; do
    [[ "$source" == */ClipShelfApp.swift ]] || sources+=("$source")
done
nice -n 15 swiftc -swift-version 5 -parse-as-library -emit-library -emit-module -module-name ClipboardCore \
    "$project_dir"/Sources/ClipboardCore/*.swift -o "$work_dir/libClipboardCore.dylib" \
    -emit-module-path "$work_dir/ClipboardCore.swiftmodule"
nice -n 15 swiftc -swift-version 5 -I "$work_dir" -L "$work_dir" -lClipboardCore \
    -Xlinker -rpath -Xlinker "$work_dir" "${sources[@]}" \
    "$project_dir/docs/screenshots/main.swift" -o "$work_dir/render"
# Use process-local languages and date formats for each set of screenshots.
for locale in en_US zh_CN; do
    nice -n 15 "$work_dir/render" "$output_dir" -AppleLanguages "(${locale%_*})" -AppleLocale "$locale"
done
iconutil -c iconset "$project_dir/Assets/ClipShelf.icns" -o "$work_dir/ClipShelf.iconset"
cp "$work_dir/ClipShelf.iconset/icon_256x256.png" "$output_dir/app-icon.png"
