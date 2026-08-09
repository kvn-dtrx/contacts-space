#!/usr/bin/env sh

# ---
# description: >-
#   Adds contacts from a file to the Apple address book
# ---

# ---

# NOTE: AppleScripts require true files as argument—process substitution will not work

# ---

set -o errexit
set -o nounset

# trap 'rm -f "${tmpvcf}"' EXIT

script="$(realpath "${0}")"
scriptdir="$(dirname "${script}")"
gitdir="$(git -C "${scriptdir}" rev-parse --show-toplevel)"

tmpvcf="${gitdir}/build/concat.vcf"
mkdir -p "$(dirname "${tmpvcf}")"

find -L "${@}" -iname "*.vcf" |
    while IFS="" read -r vcfpath; do
        cat "${vcfpath}"
    done > "${tmpvcf}"

"${scriptdir}/_add-contacts.applescript" "${tmpvcf}"
