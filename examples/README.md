---
title: Example Library
---

# Example Library

`vcards/` contains synthetic vCard 3.0 records divided between active contacts in `running/` and archived contacts in `archive/`. Names and addresses are invented.

To exercise the actual field-ordering logic without importing into Contacts, run from the repository root:

```sh
mkdir -p build/examples
awk -f bin/_sort-vcf.awk examples/vcards/running/reader_robin.vcf > build/examples/reader_robin.vcf
```

The output is another vCard; the source remains unchanged. The example invokes the field-ordering implementation directly and does not modify the source file.

For your own data library, preserve `running/` and `archive/` under the directory selected by `CONTACTS_DIR`. The `add`, `purge`, and `sync` recipes operate on the system address book; they are not part of this example.
