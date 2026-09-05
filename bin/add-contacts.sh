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

find_mtdt_root() (
    start="${1:-${PWD}}"
    root="$(CDPATH='' cd -- "${start}" 2> /dev/null && pwd -P)" || return 1
    while [ ! -f "${root}/.mtdt.yaml" ]; do
        parent="$(dirname "${root}")"
        if [ "${parent}" = "${root}" ]; then
            printf 'No .mtdt.yaml found above %s\n' "${start}" >&2
            return 1
        fi
        root="${parent}"
    done
    printf '%s\n' "${root}"
)

# trap 'rm -f "${tmpvcf}"' EXIT

script="$(realpath "${0}")"
scriptdir="$(dirname "${script}")"
gitdir="$(find_mtdt_root "${scriptdir}")"

tmpvcf="${gitdir}/build/concat.vcf"
mkdir -p "$(dirname "${tmpvcf}")"

find -L "${@}" -iname "*.vcf" |
    while IFS="" read -r vcfpath; do
        cat "${vcfpath}"
    done > "${tmpvcf}"

"${scriptdir}/_add-contacts.applescript" "${tmpvcf}"
