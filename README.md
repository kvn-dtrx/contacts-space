# Contact Management

## Synopsis

In diesem Repositorium verwaltet der Autor sein elektronisches Adressbuch. 

Jede (natürliche oder juristische) Person ist durch genau eine vCard-Datei repräsentiert. Lässt sich eine regelmäßige Kommunikation mit einer Person behaupten, befindet sich die korrespondierende Datei im Unterordner `running/`, andernfalls in `archive/`.

## Architektur

Dieses Repositorium enthält ausschließlich das **Werkzeug** zur
Kontaktverwaltung (Makefile, Skripte, Dokumentation). Die **privaten
Kontaktdaten** (vCards, Visitenkarten) liegen in einem *separaten, privaten*
Repositorium und werden hier nicht versioniert.

Das Werkzeug erfährt den Ort der privaten Daten über die Variable
`CONTACTS_DIR`, welche auf den Ordner mit den Unterordnern `running/` und
`archive/` zeigt:

```sh
# Einmalig pro Aufruf:
make add CONTACTS_DIR=/pfad/zu/my-contacts-data/vcf

# Oder dauerhaft via Umgebungsvariable:
export CONTACTS_DIR=/pfad/zu/my-contacts-data/vcf
make sync
```

Ohne explizite Angabe nutzt das Werkzeug den lokalen Standardpfad `data/vcf`.

Zum Ausprobieren stehen synthetische Beispielkontakte unter `example/vcards/` bereit:

```sh
make add CONTACTS_DIR=example/vcards
```

## Colophon

**Author:** Kevin Dietrich
