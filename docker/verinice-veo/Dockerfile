# Backend (veo-rest). Kontext: services/verinice-veo
FROM eclipse-temurin:25-jdk AS build
WORKDIR /src
COPY . .
RUN chmod +x ./gradlew && ./gradlew --no-daemon :veo-rest:bootJar -x test \
 && find veo-rest/build/libs -name '*.jar' ! -name '*-plain.jar' -exec cp {} /src/app.jar \;

FROM eclipse-temurin:25-jre
RUN useradd --system --uid 10001 veo
WORKDIR /app
COPY --from=build /src/app.jar /app/app.jar
USER 10001
EXPOSE 8070
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
