# STAGE 1: Build (The "Heavy" part)
FROM eclipse-temurin:21-jdk-alpine AS build
WORKDIR /app

# Copy only what's needed for dependency download first (improves caching)
COPY mvnw pom.xml ./
COPY .mvn .mvn
RUN ./mvnw dependency:go-offline

# Copy source and build
COPY src src
RUN ./mvnw clean package -DskipTests

# STAGE 2: Run (The "Light" part)
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Only copy the finished JAR from the build stage
COPY --from=build /app/target/*.jar app.jar

# IMPORTANT: -Xmx400m limits Java to 400MB of RAM so it doesn't kill your VM
ENTRYPOINT ["java", "-Xmx400m", "-Xms256m", "-jar", "app.jar"]

EXPOSE 8080
