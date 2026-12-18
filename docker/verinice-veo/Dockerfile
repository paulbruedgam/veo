# Backend (veo-rest), Runtime-Image.
# Das JAR wird vorher im CI gebaut (./gradlew :veo-rest:bootJar), weil das
# .dockerignore des Upstream-Repos nur veo-rest/build/libs durchlaesst.
# Kontext: services/verinice-veo
FROM eclipse-temurin:25.0.5_1-jre
RUN useradd --system --uid 10001 veo
WORKDIR /app
COPY veo-rest/build/libs/ /tmp/libs/
RUN for f in /tmp/libs/*.jar; do case "$f" in *-plain.jar) ;; *) cp "$f" /app/app.jar ;; esac; done && rm -rf /tmp/libs
USER 10001
EXPOSE 8070
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
