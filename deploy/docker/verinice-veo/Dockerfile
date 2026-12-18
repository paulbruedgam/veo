# Backend (veo-rest), Runtime-Image auf Distroless-Java (keine Shell, kein Paketmanager).
# Das JAR baut das CI (./gradlew :veo-rest:bootJar) und legt es als veo-rest/build/libs/app.jar ab.
# Das .dockerignore des Upstream-Repos laesst nur veo-rest/build/libs durch.
# Kontext: services/verinice-veo
FROM gcr.io/distroless/java25-debian13:nonroot@sha256:1824306a43ade0e23658a606e8b6bd4422778a5e5d437cfc7c4035dce32396ca
WORKDIR /app
COPY --chown=nonroot:nonroot veo-rest/build/libs/app.jar /app/app.jar
USER nonroot
EXPOSE 8070
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
