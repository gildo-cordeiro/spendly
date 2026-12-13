# Build
FROM eclipse-temurin:21-jdk-alpine AS build
WORKDIR /workspace
COPY .mvn .mvn
COPY mvnw pom.xml ./
RUN ./mvnw -B -q dependency:go-offline
COPY src src
RUN ./mvnw -B -q package -DskipTests

# Runtime
FROM eclipse-temurin:21-jre-alpine
RUN addgroup -S spendly && adduser -S spendly -G spendly
USER spendly
WORKDIR /app
COPY --from=build /workspace/target/spendly-api.jar app.jar
# A imagem roda sempre com o perfil prod (configuração só por variável de ambiente).
ENV SPRING_PROFILES_ACTIVE=prod
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75 -XX:+UseSerialGC -XX:TieredStopAtLevel=1"
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
