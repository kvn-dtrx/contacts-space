#!/usr/bin/env sh

# ---
# description: >-
#   Splits multi-vCard VCF files into individual files
# ---

# ---

set -o errexit
set -o nounset

script="$(realpath "${0}")"
scriptdir="$(dirname "${script}")"
gitdir="$(git -C "${scriptdir}" rev-parse --show-toplevel)"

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
