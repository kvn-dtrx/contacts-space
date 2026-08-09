#!/usr/bin/env sh

# ---
# description: >-
#   Sorts keys in vCard files according to the canonical field order
# ---

# ---

set -o errexit
set -o nounset

script="$(realpath "${0}")"
scriptdir="$(dirname "${script}")"
gitdir="$(git -C "${scriptdir}" rev-parse --show-toplevel)"

[ "${#}" -gt 0 ] || {
    printf "Please specify at least one vCard file or directory\n" >&2
    exit 1
}

tmp="$(mktemp "${gitdir}/build/sort-vcf.XXXXXX")"
trap 'rm -f "${tmp}"' EXIT
mkdir -p "${gitdir}/build"

find "${@}" -type f -iname "*.vcf" |
    while IFS="" read -r vcf_path; do
        awk -f "${gitdir}/scripts/_sort-vcf.awk" "${vcf_path}" > "${tmp}"
        mv "${tmp}" "${vcf_path}"
        tmp="$(mktemp "${gitdir}/build/sort-vcf.XXXXXX")"
    done
