# ---
# title: justfile for contacts-space
# ---

# ---

set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

# Location of the private vCard collection (holds running/ and archive/)
# Override: just sync contacts-dir=/path/to/contacts/
contacts-dir := env_var_or_default("CONTACTS_DIR", "mnt/data/share/vcards")

# Shows available recipes
default:
    @just --list --unsorted

# Deletes all contacts in Apple's address book
purge:
    @bin/purge-contacts.applescript

# Prepares build/concat.vcf without changing the address book
export:
    @python3 bin/prepare-vcards.py "{{contacts-dir}}/running" --output build/concat.vcf

# Adds all contacts from contacts-dir/running
add:
    @bin/add-contacts.sh "{{contacts-dir}}/running"

# Synchronises Apple's address book with contacts-dir/running
sync: purge add

# Sorts keys in all vCards under contacts-dir
sort:
    @bin/sort-vcf.sh "{{contacts-dir}}/running" "{{contacts-dir}}/archive"
