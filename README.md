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

Ohne explizite Angabe nutzt das Werkzeug den lokalen Standardpfad `data/vcf`.

Zum Ausprobieren stehen synthetische Beispielkontakte unter `examples/vcards/` bereit:

```sh
make add CONTACTS_DIR=examples/vcards
```

## Colophon

**Author:** Kevin Dietrich

## Example Library

See [the example library](examples/README.md) for self-contained sample data, its format, and local usage.
