#!/usr/bin/env awk

# ---
#  description:
#    Provides the core logic for `split-vcf.sh`
# ---

# ---

BEGIN {
    # Indicates whether current line is inside a vCard
    writing=0;
    # Default stem for file name
    fn="unknown";
    # Counter for uniqueness
    counter=0
}

# Begin of a new vCard
/^BEGIN:VCARD/ { writing=1; fn="unknown"; buffer=""; counter++ }

# Appends processed line to current buffer
writing { buffer = buffer $0 "\n" }

# Infers (sanitised) file name from FN field
/^FN:/ && writing {
    # Cuts of "FN:" from the beginning of the line
    fn_val = substr($0,4)

    gsub(/[[:space:]]+/, "-", fn_val)
    gsub(/[^a-zA-Z0-9_-]/, "_", fn_val)
    fn = tolower(fn_val)
}

# End of the current vCard; dumps buffer to disk
/^END:VCARD/ && writing {
    print fn
    writing=0
    tar_path = tar_dir "/" sprintf("%03d", counter) "_" fn ".vcf"
    print buffer > tar_path
    close(tar_path)
}
