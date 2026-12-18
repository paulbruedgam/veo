# verinice-veo-compose

Docker-Compose-Stack für **verinice.veo**, die browserbasierte Anwendung für Informationssicherheit und
Datenschutz. Das Repository bündelt die Dienste als Git-Submodule, baut daraus Container-Images und
startet den Verbund mit einer Compose-Datei.

Es gibt kein offizielles Compose-Setup von SerNet. Dieses Repository ist ein inoffizieller Ansatz und
steht in keiner Verbindung zur SerNet GmbH (siehe [Marken](#marken)).

## Inhalt

- `services/` – Upstream-Repositories als Git-Submodule, auf gepinnte Versionen festgelegt
- `compose.yaml` – Stack mit allen Diensten und Infrastruktur
- `deploy/config/` – Konfigurations-Overrides je Dienst (werden als `application.properties` eingebunden)
- `deploy/keycloak/` – Realm-Vorlage `verinice-veo` (ohne Schlüssel und Secrets, Keycloak erzeugt sie beim Import)
- `deploy/db/init/` – Anlage der zusätzlichen Datenbanken für History und Forms
- `deploy/docker/` – Dockerfiles für Backend, Reporting und OS-Patch-Schicht
- `scripts/setup-env.sh` – erzeugt die `.env` mit zufälligen Secrets
- `versions.env` – zentrale Versionspins für Images und CI
- `.github/workflows/` – Image-Build, Sicherheitsprüfung und Wochen-Scan

## Dienste und Ports

| Dienst | Zweck | Port (Host) |
|---|---|---|
| veo-web | Browser-Oberfläche | 8080 |
| veo-rest | Backend-API (Kern) | 8070 |
| veo-reporting | Berichte (PDF und weitere Formate) | 8081 |
| veo-forms | Formularvorlagen | 8083 |
| veo-history | Änderungshistorie | 8084 |
| veo-accounts | Benutzerverwaltung | 8099 |
| keycloak | Anmeldung und Autorisierung (OIDC) | 8180 |
| postgres | Datenbanken | intern |
| rabbitmq | Ereignisse zwischen den Diensten | intern (Management-UI nicht veröffentlicht) |

Die Dienste sprechen über RabbitMQ miteinander. Das Routing-Präfix ist `veo.message.`
und muss bei allen Diensten gleich sein.

## Voraussetzungen

- Docker Engine mit Compose v2 (`docker compose version`)
- Git mit Unterstützung für Submodule
- Ca. 4 GB RAM für den vollständigen Stack (Richtwert)
- Für Image-Builds im Repository: JDK 25 (nur nötig, wenn die JARs lokal gebaut werden)

## Schnellstart

```bash
git clone --recurse-submodules https://github.com/paulbruedgam/verinice-veo-compose.git
cd verinice-veo-compose

# .env mit zufälligen Secrets erzeugen
./scripts/setup-env.sh

# Images laden (aus GHCR) und Stack starten
docker compose pull
docker compose up -d
```

Danach:

1. Keycloak öffnen: `http://localhost:8180/auth/admin` (Benutzer und Passwort aus der `.env`).
2. Das Realm `verinice-veo` ist beim ersten Start automatisch importiert.
3. Einen Benutzer im Realm anlegen.
4. Das Secret des Clients `veo-accounts` unter *Clients → veo-accounts → Credentials* auslesen und als
   `VEO_ACCOUNTS_KEYCLOAK_CLIENTS_SERVICE_SECRET` in die `.env` eintragen. Danach
   `docker compose up -d veo-accounts` ausführen.
5. Web-Oberfläche öffnen: `http://localhost:8080`

Die Anwendung ist für lokale Tests gedacht. Für den Serverbetrieb siehe [Produktivbetrieb](#produktivbetrieb).

## Konfiguration

**Secrets und Versionen** stehen in der `.env`. Vorlage ist `.env.example`. `scripts/setup-env.sh` füllt sie
aus. Die `.env` ist per `.gitignore` vom Commit ausgeschlossen.

**Dienstkonfiguration** liegt in `deploy/config/*.properties`. Diese Dateien werden in den Container nach
`/app/config/application.properties` eingebunden. Enthalten sind Datenbank-URLs, Issuer und JWK-Adressen,
Routing-Präfixe und CORS-Ursprünge. Passwörter kommen nie aus diesen Dateien, sondern aus der `.env`.

**Realm:** Die Vorlage in `deploy/keycloak/verinice-veo-realm.json` enthält Clients, Rollen und Gruppen. Schlüssel und
Client-Secrets sind entfernt. Keycloak erzeugt sie beim ersten Import.

## Versionen und Pins

- Anwendungen: Tags in `versions.env` und Submodule auf denselben Tag.
- Infrastruktur: `postgres:18.6`, `rabbitmq:4.4.2-management`, `quay.io/keycloak/keycloak:26.8.3`.
- **PostgreSQL 17 → 18:** Ein bestehendes `pgdata`-Volume aus PostgreSQL 17 startet mit 18 nicht. Vor einem Update mit Daten `pg_dumpall` oder `pg_upgrade` nutzen.
- Base-Images der eigenen Dockerfiles: `eclipse-temurin:27.0.1.1_4-jre`.
- GitHub Actions sind auf Commit-SHAs gepinnt. Dependabot pflegt die Pins (`.github/dependabot.yml`).

## Versionen aktualisieren

1. `versions.env` auf die gewünschten Tags setzen.
2. Submodule auf den Tag umstellen:
   `cd services/<repo> && git fetch --tags && git checkout <tag> && cd ../..`
3. `git add services/<repo> versions.env && git commit`
4. Push auf `main` startet den Image-Build. Danach `scripts/setup-env.sh` ausführen, damit die `.env` die
   neuen Versionen übernimmt.

## CI und Sicherheitsprüfungen

Die Workflows liegen unter `.github/workflows/`:

- **Build images:** Lint der Dockerfiles mit hadolint, dann pro Dienst JAR-Build, Image-Build, Trivy-Scan und
  Push nach GHCR. Ein Scan mit CRITICAL- oder HIGH-Findings mit verfügbarem Fix bricht den Build ab.
  Apt-basierte Images bekommen vor dem Scan ein `apt upgrade`.
- **Weekly image scan:** Montags 03:17 UTC werden die aktuellen Images aus GHCR erneut mit Trivy geprüft.
- **Validate:** `docker compose config` und shellcheck für `scripts/setup-env.sh` laufen vor dem Build.
- Doku-Änderungen (`*.md`, LICENSE, NOTICE) lösen keinen Build aus.

Sicherheitsrelevante Entscheidungen:

- Das Ubuntu-Basisimage von `veo-backend` und `veo-reporting` enthält `/usr/bin/pebble`. Das Binary wird im
  OS-Patch-Schritt entfernt, weil es zu verinice.veo nicht gehört und eine Go-stdlib-CVE mitbringt.
- Das Upstream-Webimage ist auf einen Digest gepinnt und wird unverändert gebaut.

## Produktivbetrieb

Dieser Stack ist für Tests gebaut. Vor einem Betrieb mit echten Daten ist mindestens Folgendes nötig:

- **Keycloak:** `start-dev` durch `start` mit TLS ersetzen, eigener Hostname (`KC_HOSTNAME`), Admin-Zugang absichern.
- **Reverse Proxy mit TLS** vor Web, Backend und den übrigen Diensten. Alle Adressen in `compose.yaml`
  und `deploy/config/*.properties` anpassen (derzeit `localhost`).
- **Redirect-URIs und Web-Origins** im Realm-Client `veo-on-premise` auf die echte Domain setzen.
- **Secrets:** Passwörter in der `.env` rotieren. Die `.env` nie committen.
- **Images öffentlich oder mit Login:** Die GHCR-Pakete müssen auf dem Server ladbar sein.
- **Backups** für die Volumes `pgdata` und die Keycloak-Daten.

## Sicherheit melden

Sicherheitslücken in diesem Repository bitte über die private Meldefunktion von GitHub melden (siehe [SECURITY.md](SECURITY.md)).
Sicherheitslücken in verinice.veo selbst gehören an die SerNet GmbH bzw. in die Upstream-Repositories.
Fragen zu diesem Compose-Setup gehören in die Issues dieses Repositories.

## Lizenz

Dieses Repository steht unter der **GNU Affero General Public License v3.0** (siehe [LICENSE](LICENSE)).
Die eingebundenen Anwendungen stehen ebenfalls unter AGPL-3.0. Details und Copyright-Hinweise stehen in [NOTICE](NOTICE).

## Marken

"SerNet" und "verinice" sind eingetragene Marken der SerNet GmbH. Dieses Repository ist kein Produkt
und keine Empfehlung der SerNet GmbH. Die Namen dienen nur der Beschreibung der eingebundenen Software.
