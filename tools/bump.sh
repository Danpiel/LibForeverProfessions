#!/usr/bin/env bash
# The next release: today's date as its version (YYYY.MM.DD, then YYYY.MM.DD.2, .3 for later ones the
# same day, past any tag that has it and past the version there is), written into LibForeverProfessions.toc and LibForeverProfessions.lua (its
# version and LibStub minor, YYYYMMDDNN, so a newer copy wins in game), and a section for it at the
# top of CHANGELOG.md with the notes given (and the lines under "## Unreleased", if any). Prints the
# version. Run from the repository root.
#
#   tools/bump.sh <notes.md> [YYYY.MM.DD]
set -euo pipefail

notes=$1
day=${2:-$(date -u +%Y.%m.%d)}
[[ $day =~ ^[0-9]{4}\.[0-9]{2}\.[0-9]{2}$ ]] || { echo "bump.sh: not a date: $day" >&2; exit 1; }

current=$(tr -d '\r' < LibForeverProfessions.toc | awk -F': *' '/^## Version:/ { print $2; exit }')
n=1
version=$day
while git rev-parse -q --verify "refs/tags/v$version" > /dev/null || [[ $version == "$current" ]]; do
	n=$(( n + 1 ))
	version="$day.$n"
done
(( n <= 99 )) || { echo "bump.sh: too many releases on $day" >&2; exit 1; }
minor=$(printf '%s%02d' "${day//./}" "$n")
current_minor=$(sed -n 's/^local MAJOR, MINOR = "LibForeverProfessions-1.0", \([0-9]*\)$/\1/p' LibForeverProfessions.lua)
if (( minor <= current_minor )); then
	echo "bump.sh: $version ($minor) isn't past $current ($current_minor)" >&2
	exit 1
fi

sed -i "s/^## Version: .*/## Version: $version/" LibForeverProfessions.toc
sed -i "s/^local MAJOR, MINOR = \"LibForeverProfessions-1.0\", [0-9]*$/local MAJOR, MINOR = \"LibForeverProfessions-1.0\", $minor/" LibForeverProfessions.lua
sed -i "s/^lib.version = \".*\"$/lib.version = \"$version\"/" LibForeverProfessions.lua

# the title line, then the new section, then the rest as it was. A section "## Unreleased" right
# under the title (changes to the library itself, noted by hand) becomes the new one: its lines
# first, then the notes given (what changed in the data).
first=$(awk '/^## / { print; exit }' CHANGELOG.md)
{
	head -n 1 CHANGELOG.md
	echo
	echo "## $version"
	echo
	if [[ $first == "## Unreleased" ]]; then
		awk '/^## / { n++; next } n == 1 && NF' CHANGELOG.md
		cat "$notes"
		echo
		awk '/^## / { n++ } n >= 2' CHANGELOG.md
	else
		cat "$notes"
		tail -n +2 CHANGELOG.md
	fi
} > CHANGELOG.md.new
mv CHANGELOG.md.new CHANGELOG.md

echo "$version"
