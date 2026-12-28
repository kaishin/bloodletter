#!/bin/sh
# Puts the app that is drawn by Blood's `ui` together for macOS: the program, its fonts and manual, and
# Blood's compiler. The result needs nothing else and no network. Run `tools/setup.sh` first.
#   out/native/Bloodletter.app    signed for this computer only
#   out/native/Bloodletter.dmg    the same as a disk image, which `tools/sign-mac.sh` signs for other Macs
set -eu

cd "$(dirname "$0")/.."
export PATH="$HOME/.blood/bin:$PATH"
[ "$(uname -s)" = Darwin ] || { echo "package-gui: this makes the Mac app only" >&2; exit 1; }
blood_version=$(sed -n 's/^ *toolchain: "\(.*\)"$/\1/p' workspace.blood)
version=$(sed -n 's/^pub const VERSION: str = "\(.*\)"$/\1/p' pkg/app/src/mcp.blood)
[ -n "$version" ] || { echo "package-gui: no version in pkg/app/src/mcp.blood" >&2; exit 1; }
toolchain=$HOME/.blood/toolchains/v$blood_version

app=out/native/Bloodletter.app
lib=$app/Contents/Resources/lib/bloodletter
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$lib/assets"
blood build pkg/gui --release -o "$app/Contents/MacOS/bloodletter"
tools/compiler-beside.sh "$lib"
cp web/src/fonts/*.woff2 "$lib/assets/"
node tools/manual.mjs > "$lib/assets/manual.json"
cp web/manual/programs.md web/manual/editors.md "$lib/assets/"
# The program looks for `lib` beside the folder that it is in.
ln -s Resources/lib "$app/Contents/lib"
cat LICENSE "$toolchain/LICENSE" "$toolchain/THIRD-PARTY-NOTICES.md" "$toolchain/UNICODE-LICENSE.txt" web/src/fonts/*.txt > "$app/Contents/Resources/licenses.txt"

icons=out/native/bloodletter.iconset
rm -rf "$icons"
mkdir "$icons"
for size in 16 32 128 256; do
	sips -z $size $size web/public/icon-512.png --out "$icons/icon_${size}x$size.png" > /dev/null
	sips -z $((size * 2)) $((size * 2)) web/public/icon-512.png --out "$icons/icon_${size}x$size@2x.png" > /dev/null
done
cp web/public/icon-512.png "$icons/icon_512x512.png"
iconutil -c icns "$icons" -o "$app/Contents/Resources/bloodletter.icns"
rm -rf "$icons"

oldest=$(otool -l "$app/Contents/MacOS/bloodletter" "$lib/blood" | awk '$1 == "minos" { print $2 }' | sort -V | tail -1)
[ -n "$oldest" ] || { echo "package-gui: can't tell which macOS the programs need" >&2; exit 1; }
sed "s/VERSION/$version/; s/OLDEST/$oldest/" pkg/gui/mac/Info.plist > "$app/Contents/Info.plist"
plutil -lint -s "$app/Contents/Info.plist"
chmod -R u+w,a+rX "$app"
# The compiler keeps the signature that it came with. Another one would change its bytes, and it only
# takes a library that was made for exactly those.
codesign --force --options runtime --sign - "$app"
codesign --verify --deep --strict "$app"
cmp "$toolchain/blood" "$lib/blood"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R "$app" "$work/"
ln -s /Applications "$work/Applications"
rm -f out/native/Bloodletter.dmg
hdiutil create -quiet -volname Bloodletter -srcfolder "$work" -format UDZO out/native/Bloodletter.dmg
du -sh "$app" out/native/Bloodletter.dmg
