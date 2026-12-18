# Mitwirken

Danke für dein Interesse an diesem Projekt. Dieses Repository enthält nur die Compose-Konfiguration und die Build-Pipeline.
Den Quellcode von verinice.veo bearbeitest du in den Upstream-Repositories von SerNet.

## Vorgehen

1. Issue oder Diskussion öffnen, bevor du größere Änderungen angehst.
2. Branch von `main` anlegen, eine Änderung pro Pull Request.
3. Vor dem Öffnen des PRs lokal prüfen:
   - `docker compose config --quiet` (mit `.env` aus `.env.example`)
   - `shellcheck scripts/*.sh`
   - `hadolint` für Dockerfiles unter `deploy/docker/`
4. Der PR braucht einen grünen Lauf von „Build images“.

## Regeln

- Keine Secrets committen. `.env` bleibt in `.gitignore`.
- Versionen nur über `versions.env` und die Submodule ändern.
- Externe Images und GitHub Actions auf Tag oder Commit-SHA pinnen.
- Reine Dokumentationsänderungen lösen keine CI-Pipeline aus.

## Sicherheitsprobleme

Bitte nicht als öffentliches Issue melden. Siehe [SECURITY.md](SECURITY.md).

## Lizenz

Mit deinem Beitrag stimmst du zu, dass er unter AGPL-3.0 steht (siehe [LICENSE](LICENSE)).
