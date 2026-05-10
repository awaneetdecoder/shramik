# ============================================
# Multi-stage Docker build for Spring Boot
# Stage 1 (builder): compiles Java code
# Stage 2 (runtime): runs only the JAR (smaller final image)
# ============================================

# Stage 1: Build the application
FROM eclipse-temurin:17-jdk-alpine AS builder

WORKDIR /app

# Copy Maven wrapper and pom.xml first (Docker caches this layer)
# If pom.xml doesn't change, Maven doesn't re-download dependencies
COPY mvnw pom.xml ./
COPY .mvn .mvn

# Download dependencies (cached by Docker if pom.xml unchanged)
RUN ./mvnw dependency:go-offline -B

# Copy source code and build the JAR
COPY src src
RUN ./mvnw package -DskipTests

# Stage 2: Minimal runtime image (only JRE, not full JDK)
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# Copy only the built JAR from Stage 1 (not all the Maven files)
COPY --from=builder /app/target/shramiklink-backend-1.0.0.jar app.jar

# Expose port 8080 (the port Spring Boot listens on)
EXPOSE 8080

# Start the app when container launches
ENTRYPOINT ["java", "-jar", "app.jar"]
