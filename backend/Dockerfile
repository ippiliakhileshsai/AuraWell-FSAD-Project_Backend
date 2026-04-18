# ── Stage 1: Build — use a standard JDK and add Maven ────────────────
FROM eclipse-temurin:17-jdk-alpine AS build
WORKDIR /app

# Install Maven for the build phase
RUN apk add --no-cache maven bash

# Copy pom.xml first to cache dependencies separately
COPY pom.xml ./

# Pre-fetch all dependencies
RUN mvn dependency:go-offline -B

# Now copy the source code and build the JAR
COPY src ./src
RUN mvn package -DskipTests -B

# ── Stage 2: Runtime — lightweight JRE only ────────────────────────
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

# Security: Don't run as root
RUN addgroup -S aurawell && adduser -S aurawell -G aurawell
USER aurawell

# Copy the JAR from the build stage (Maven always names it in target folder)
COPY --from=build /app/target/*.jar app.jar

# Port must be exposed for Railway
EXPOSE 8080

# Environment variables for optimal JVM performance in containers
ENTRYPOINT ["java", \
  "-XX:+UseContainerSupport", \
  "-XX:MaxRAMPercentage=75.0", \
  "-Djava.security.egd=file:/dev/./urandom", \
  "-jar", "app.jar"]
