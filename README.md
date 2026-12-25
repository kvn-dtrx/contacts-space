# Contacts Space

## Synopsis

Workspace repository for tooling around the `contacts` data stem. Private
contact data (vCards, calling cards) lives in the separate `contacts`
repository and is not versioned here.

Jede (natürliche oder juristische) Person ist durch genau eine vCard-Datei
repräsentiert. Lässt sich eine regelmäßige Kommunikation mit einer Person
behaupten, befindet sich die korrespondierende Datei im Unterordner
`running/`, andernfalls in `archive/`.

Jede vCard führt ein beständiges `UID:urn:uuid:…`; der Sortierer ordnet dieses
Feld unmittelbar nach `VERSION` ein.

## Architektur

Dieses Repositorium enthält das **Workspace-Werkzeug** zur Kontaktverwaltung
(Makefile, Skripte, Dokumentation). Die **privaten Kontaktdaten** liegen in
`contacts`.

Das Werkzeug erfährt den Ort der privaten Daten über die Variable
`CONTACTS_DIR`, welche auf den Ordner mit den Unterordnern `running/` und
`archive/` zeigt:

```sh
# Einmalig pro Aufruf:
make add CONTACTS_DIR=/pfad/zu/contacts/vcf

# Oder dauerhaft via Umgebungsvariable:
export CONTACTS_DIR=/pfad/zu/contacts/vcf
make sync
```

Ohne explizite Angabe nutzt das Werkzeug den lokalen Standardpfad `mnt/data/share/vcards`.

Zum Ausprobieren stehen synthetische Beispielkontakte unter `examples/vcards/` bereit:

```sh
make add CONTACTS_DIR=examples/vcards
```

## Colophon

**Author:** Kevin Dietrich

## Example Library

See [the example library](examples/README.md) for self-contained sample data, its format, and local usage.

## Export and Import Preparation

`just export` (or `make export`) writes `build/concat.vcf` without opening Contacts or changing the address book. `add` and `sync` use the same preparation before import.

The export omits recognised academic name prefixes and suffixes, including `Dr. rer. nat.`, `M.A.` and `PhD`, from the structured `N` property. A matching affix at the edge of `FN` is removed too. Ordinary suffixes such as `Jr.` and `III`, unknown affixes, and the original source vCards are retained. The list of recognised qualifications is in `bin/prepare-vcards.py`.

Multiple `NOTE` properties are combined into one multiline note, using vCard newline escapes, because Apple Contacts retains only the last separate note on import. Existing escapes and folded text are preserved; generated lines use UTF-8-safe folding and CRLF endings.

Preparation tests use synthetic contacts and do not touch the system address book:

```sh
python3 -m unittest discover -s tests
```
