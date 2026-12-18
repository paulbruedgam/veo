# Reporting (veo-reporting), Runtime-Image auf Distroless-Java (keine Shell, kein Paketmanager).
# Das JAR baut das CI (./gradlew bootJar) und legt es als build/libs/app.jar ab.
# Kontext: Repo-Root.
# Hinweis: PDF-Erzeugung (openhtmltopdf/PDFBox) braucht Schriften. Distroless hat keine Systemschriften
# und kein fontconfig. Auf dem Server PDF-Export testen; bei Fehlern Schriften als Dateien mitliefern.
FROM gcr.io/distroless/java25-debian13:nonroot@sha256:1824306a43ade0e23658a606e8b6bd4422778a5e5d437cfc7c4035dce32396ca
LABEL org.opencontainers.image.licenses="AGPL-3.0"
LABEL org.opencontainers.image.source="https://github.com/SerNet/verinice-veo-reporting"
WORKDIR /app
COPY --chown=nonroot:nonroot services/verinice-veo-reporting/build/libs/app.jar /app/app.jar
USER nonroot
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
