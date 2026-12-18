# Sicherheitsrichtlinie

## Sicherheitslücken melden

Bitte melde Sicherheitslücken in **diesem Repository** (Compose-Setup, Skripte, Dockerfiles, Workflows)
über die private Meldefunktion von GitHub: *Security → Report a vulnerability*.
Bitte keine öffentlichen Issues für Sicherheitsthemen eröffnen.

Lücken in der Anwendung verinice.veo selbst melde bitte an die SerNet GmbH bzw. in den jeweiligen
Upstream-Repositories unter https://github.com/SerNet.

## Umfang

- Das Repository enthält keine Zugangsdaten. `.env` wird nicht committet, `.env.example` enthält nur Platzhalter.
- Die Realm-Vorlage enthält keine Schlüssel und keine Client-Secrets. Keycloak erzeugt diese beim Import.
- Images werden im CI gebaut, mit Trivy auf CRITICAL und HIGH (mit verfügbarem Fix) geprüft und
  wöchentlich erneut gescannt. Ein Build mit solchen Findings wird nicht gepusht.

## Unterstützte Versionen

Nur der Stand auf `main` mit den in `versions.env` festgelegten Versionen wird betreut.
