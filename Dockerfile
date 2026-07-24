# ============================================================
# Stage 1: Build the JAR using Maven
# ============================================================
FROM maven:3.9-eclipse-temurin-21-alpine AS builder
WORKDIR /app

# Cache dependencies
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Build application
COPY src ./src
RUN mvn clean package -DskipTests -B

# ============================================================
# Stage 2: Minimal JRE runtime image
# ============================================================
FROM eclipse-temurin:21-jre-alpine AS runtime
WORKDIR /app

# Security: run as non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

# Copy the executable JAR
COPY --from=builder /app/target/*.jar app.jar

# Expose port and start application
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
