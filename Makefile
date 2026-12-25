# ---
# title: Makefile for contacts-space
# ---

# ---

# Location of the private vCard collection (holds running/ and archive/).
# Kept in a separate, private repository. Override per invocation or via env:
#   make add CONTACTS_DIR=/path/to/contacts/vcf
CONTACTS_DIR ?= mnt/data/share/vcards

.PHONY: help purge export add sync sort

help: ## Displays available targets with description
	@printf "Available targets for make:\n"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
	awk 'BEGIN {FS = ":.*?## "}; {printf "  %-13s: %s\n", $$1, $$2}'

purge: ## Deletes all contacts in Apple's address book
	@bin/purge-contacts.applescript

export: ## Prepares build/concat.vcf without changing the address book
	@python3 bin/prepare-vcards.py "$(CONTACTS_DIR)/running" --output build/concat.vcf

add: ## Adds all contacts from CONTACTS_DIR/running
	@bin/add-contacts.sh "$(CONTACTS_DIR)/running"

sync: purge add ## Synchronises Apple's address book with all contacts from CONTACTS_DIR/running

sort: ## Sorts keys in all vCards under CONTACTS_DIR
	@bin/sort-vcf.sh "$(CONTACTS_DIR)/running" "$(CONTACTS_DIR)/archive"
