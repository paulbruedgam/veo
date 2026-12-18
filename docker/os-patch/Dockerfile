# Spielt OS-Sicherheitsupdates (apt) auf ein bereits gebautes Image ein.
# Wird im CI direkt vor dem Trivy-Scan gebaut; die Ausgabe ersetzt das Tag des Basis-Images.
# Nur fuer apt-basierte Images (nicht distroless).
ARG BASE
# hadolint ignore=DL3006
FROM ${BASE}
ARG ORIG_USER=root
USER root
# hadolint ignore=DL3005
RUN apt-get update \
 && apt-get -y --no-install-recommends upgrade \
 && rm -rf /var/lib/apt/lists/* \
 && rm -f /usr/bin/pebble
USER ${ORIG_USER}
