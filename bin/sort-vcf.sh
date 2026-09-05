#!/usr/bin/env sh

# ---
# description: >-
#   Sorts keys in vCard files according to the canonical field order
# ---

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

script="$(realpath "${0}")"
scriptdir="$(dirname "${script}")"
gitdir="$(find_mtdt_root "${scriptdir}")"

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
