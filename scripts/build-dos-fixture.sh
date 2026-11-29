#!/bin/bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd)
if [[ $# != 1 ]]; then
    printf '%s\n' 'Usage: build-dos-fixture.sh <output.com>' >&2
    exit 2
fi

object_file=$(mktemp "${TMPDIR:-/tmp}/playport-beacon.XXXXXXXX")
trap 'rm -f "$object_file"' EXIT
xcrun clang --target=i386-none-elf -c "$repo_root/fixtures/dos/beacon.s" -o "$object_file"
relocations=$(xcrun llvm-objdump --reloc "$object_file")
if [[ "$relocations" == *"RELOCATION RECORDS"* ]]; then
    printf '%s\n' 'The DOS fixture must be position-resolved by the assembler.' >&2
    exit 1
fi
xcrun llvm-objdump --full-contents --section=.text "$object_file" |
    awk '/^ [[:xdigit:]]{4} / { print substr($0, 7, 35) }' |
    xxd -r -p > "$1"
test -s "$1"
