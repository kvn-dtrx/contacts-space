#!/usr/bin/env sh

# ---
# description: >-
#   Splits multi-vCard VCF files into individual files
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
    printf "Please specify at least one path to which your vCards are subordinate\n" >&2
    exit 1
}

i=0
find "${@}" -type f -iname "*.vcf" |
    while IFS="" read -r src_path; do
        i="$((i + 1))"
        base="$(basename "${src_path}" .vcf)"
        base="${base}_$(printf "%03d" "${i}")"
        n="$(grep -c "^BEGIN:VCARD" "${src_path}")"
        [ "${n}" -le 1 ] && {
            printf "File does not contain multiple vCards: %s\n" "${src_path}"
            return
        }
        tar_dir="${gitdir}/build/${base}"
        mkdir -p "${tar_dir}"
        awk -f "${gitdir}/scripts/_split-vcf.awk" \
            -v tar_dir="${tar_dir}" \
            build/concat.vcf
        # -f "${src_path}"
    done
