# ---
# title: Makefile for contact-management
# ---

# ---

# Location of the private vCard collection (holds running/ and archive/).
# Kept in a separate, private repository. Override per invocation or via env:
#   make add CONTACTS_DIR=/path/to/my-contacts-data/vcf
CONTACTS_DIR ?= data/vcf

.PHONY: help purge add sync sort

help: ## Displays available targets with description
	@printf "Available targets for make:\n"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
	awk 'BEGIN {FS = ":.*?## "}; {printf "  %-13s: %s\n", $$1, $$2}'

purge: ## Deletes all contacts in Apple's address book
	@scripts/purge-contacts.applescript

add: ## Adds all contacts from CONTACTS_DIR/running
	@scripts/add-contacts.sh "$(CONTACTS_DIR)/running"

sync: purge add ## Synchronises Apple's address book with all contacts from CONTACTS_DIR/running

sort: ## Sorts keys in all vCards under CONTACTS_DIR
	@scripts/sort-vcf.sh "$(CONTACTS_DIR)/running" "$(CONTACTS_DIR)/archive"
