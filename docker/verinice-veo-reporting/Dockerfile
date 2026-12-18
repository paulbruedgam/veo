# Reporting (veo-reporting), Runtime-Image.
# JAR wird vorher im CI gebaut (./gradlew bootJar). Kontext: services/verinice-veo-reporting
FROM eclipse-temurin:25-jre
RUN useradd --system --uid 10001 veo
WORKDIR /app
COPY services/verinice-veo-reporting/build/libs/ /tmp/libs/
RUN cp "$(ls /tmp/libs/*.jar | grep -v -- '-plain.jar' | head -1)" /app/app.jar && rm -rf /tmp/libs
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
