#!/bin/sh
# Copies the pinned Blood compiler into the folder $1, with the part of its library that a check needs.
set -eu

blood_version=$(sed -n 's/^ *toolchain: "\(.*\)"$/\1/p' "$(dirname "$0")/../workspace.blood")
toolchain=$HOME/.blood/toolchains/v$blood_version
[ -x "$toolchain/blood" ] || { echo "compiler-beside: Blood $blood_version isn't installed; run tools/setup.sh" >&2; exit 1; }

mkdir -p "$1/std-store" "$1/share"
cp "$toolchain/blood" "$1/"
# The tutor reads Blood's guides, and Blood looks for them here.
cp -R "$toolchain/share/guide" "$1/share/"
cp "$toolchain/std-store/sysroot.k2" "$1/std-store/"
# `proofs` would more than double the download. Blood makes them itself the first time, and the app
# sees to that while the learner reads. `std-archive` is for building programs.
(cd "$toolchain/std-store" && find k2-std -type f ! -path '*/proofs/*' ! -path '*/std-archive/*') | while read -r file; do
	mkdir -p "$1/std-store/$(dirname "$file")"
	cp "$toolchain/std-store/$file" "$1/std-store/$file"
done
