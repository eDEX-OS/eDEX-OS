#!/usr/bin/env bash
# Split an ISO bigger than GitHub's 2 GiB release-asset limit into numbered parts
# (<iso>.part00, .part01, ...). The .sha256/.sha512 files keep describing the joined ISO:
#   cat edex-os-x86_64-*.iso.part* > edex-os-x86_64-X.iso && sha256sum -c edex-os-x86_64-X.iso.sha256
# Usage: scripts/split-iso.sh out/edex-os-x86_64-X.iso   (removes the ISO when it was split)
set -euo pipefail
iso=${1:?usage: split-iso.sh <iso>}
limit=2147483648
size=$(stat -c %s "$iso")
if [ "$size" -lt "$limit" ]; then
    echo "$iso is $size bytes; no split needed"
    exit 0
fi
split -b 1900M -d -a 2 "$iso" "$iso.part"
( cd "$(dirname "$iso")" && sha256sum "$(basename "$iso")".part* > "$(basename "$iso").parts.sha256" )
rm -f -- "$iso"
ls -l "$iso".part*
