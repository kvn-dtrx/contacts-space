---
title: Example Library
---

# Example Library

`share/vcards/` contains two fictional vCard 3.0 records: an active contact in `running/` and an archived contact in `archive/`. Names and addresses are invented. The older `example/vcards/` collection remains separate.

To exercise the actual field-ordering logic without importing into Contacts, run from the repository root:

```sh
mkdir -p build/examples
awk -f bin/_sort-vcf.awk examples/share/vcards/running/reader_robin.vcf > build/examples/reader_robin.vcf
```

The output is another vCard; the source remains unchanged. The shell sorting wrapper currently refers to an old `scripts/` path, so this example invokes its existing AWK implementation directly.

For your own data library, preserve `running/` and `archive/` under the directory selected by `CONTACTS_DIR`. The `add`, `purge`, and `sync` recipes operate on the system address book; they are not part of this example.
