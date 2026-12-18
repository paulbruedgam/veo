# Reporting (veo-reporting), Runtime-Image.
# JAR wird vorher im CI gebaut (./gradlew bootJar). Kontext: services/verinice-veo-reporting
FROM eclipse-temurin:27.0.1.1_4-jre
RUN useradd --system --uid 10001 veo
LABEL org.opencontainers.image.licenses="AGPL-3.0"
LABEL org.opencontainers.image.source="https://github.com/SerNet/verinice-veo-reporting"
WORKDIR /app
COPY services/verinice-veo-reporting/build/libs/ /tmp/libs/
RUN for f in /tmp/libs/*.jar; do case "$f" in *-plain.jar) ;; *) cp "$f" /app/app.jar ;; esac; done && rm -rf /tmp/libs
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
