# Build stage
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /workspace
COPY ../../pom.xml /workspace/parent-pom.xml
COPY pom.xml /workspace/pom.xml
COPY src /workspace/src
RUN mvn -B -ntp -f pom.xml package -DskipTests

# Runtime stage
FROM eclipse-temurin:17-jre-jammy
RUN groupadd --system --gid 1000 vastusetu && \
    useradd --system --uid 1000 --gid vastusetu --create-home --shell /bin/false vastusetu
RUN apt-get update && apt-get install -y --no-install-recommends curl tini && rm -rf /var/lib/apt/lists/*
USER vastusetu
WORKDIR /app
COPY --from=build --chown=vastusetu:vastusetu /workspace/target/*.jar /app/app.jar
EXPOSE 8101
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
    CMD curl --fail --silent http://localhost:9101/actuator/health || exit 1
ENTRYPOINT ["/usr/bin/tini", "--", "sh", "-c", "exec java $JAVA_OPTS -jar /app/app.jar"]
