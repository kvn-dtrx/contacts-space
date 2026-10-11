#!/usr/bin/env awk

# ---
#  description:
#    Provides the core logic for `sort-vcf.sh`
# ---

# ---

BEGIN {
    n = 0
    order[++n] = "BEGIN:VCARD"
    order[++n] = "VERSION"
    order[++n] = "UID"
    order[++n] = "FN"
    order[++n] = "N"
    order[++n] = "ADR;TYPE=work"
    order[++n] = "ADR;TYPE=home"
    order[++n] = "TEL;TYPE=home,voice"
    order[++n] = "TEL;TYPE=home,cell"
    order[++n] = "TEL;TYPE=work,voice"
    order[++n] = "TEL;TYPE=work,cell"
    order[++n] = "EMAIL;TYPE=work"
    order[++n] = "EMAIL;TYPE=home"
    order[++n] = "BDAY"
    order[++n] = "DEATHPLACE"
    order[++n] = "DEATHDATE"
    order[++n] = "ORG"
    order[++n] = "NOTE"
    order[++n] = "END:VCARD"

    for (i = 1; i <= n; i++) {
        rank[order[i]] = i
    }

    line_count = 0
    in_card = 0
}

function line_key(line,    pos) {
    if (line == "BEGIN:VCARD") {
        return "BEGIN:VCARD"
    }
    if (line == "END:VCARD") {
        return "END:VCARD"
    }

    pos = index(line, ":")
    if (pos > 0) {
        return substr(line, 1, pos - 1)
    }

    return line
}

function line_rank(line,    key) {
    key = line_key(line)
    if (key == "END:VCARD") {
        return 2000
    }
    if (key in rank) {
        return rank[key]
    }

    return 1000
}

function flush_card(    i, j, key, tmp_key, tmp_line) {
    for (i = 1; i <= line_count; i++) {
        sort_keys[i] = line_rank(lines[i]) * 10000 + i
    }

    for (i = 2; i <= line_count; i++) {
        j = i
        while (j > 1 && sort_keys[j] < sort_keys[j - 1]) {
            tmp_key = sort_keys[j]
            sort_keys[j] = sort_keys[j - 1]
            sort_keys[j - 1] = tmp_key

            tmp_line = lines[j]
            lines[j] = lines[j - 1]
            lines[j - 1] = tmp_line

            j--
        }
    }

    for (i = 1; i <= line_count; i++) {
        print lines[i]
    }

    line_count = 0
}

/^BEGIN:VCARD/ {
    if (in_card) {
        flush_card()
    }

    in_card = 1
    lines[++line_count] = $0
    next
}

in_card {
    lines[++line_count] = $0

    if ($0 == "END:VCARD") {
        flush_card()
        in_card = 0
    }

    next
}

END {
    if (in_card) {
        flush_card()
    }
}
