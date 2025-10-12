# ---- Stage 1: Build the application using Maven ----
FROM maven:3.9-eclipse-temurin-21 AS build

# Set working directory inside the build container
WORKDIR /app

# Copy the Maven descriptor first (for dependency caching)
COPY pom.xml .

# Download all dependencies (for faster subsequent builds)
RUN mvn -B -ntp dependency:go-offline

# Copy the source code
COPY src ./src

# Build the application (skip tests for faster CI/CD builds)
RUN mvn -B -ntp clean package -DskipTests


# ---- Stage 2: Create a lightweight runtime image ----
FROM eclipse-temurin:21-jre-alpine

# Set working directory inside the runtime container
WORKDIR /app

# Copy the built JAR file from the previous stage
COPY --from=build /app/target/*.jar app.jar

# Expose the internal port used by the Spring Boot app
EXPOSE 8080

# Run the application
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
