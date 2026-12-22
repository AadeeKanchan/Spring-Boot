# Spring Boot Starter Template

A clean, minimal Spring Boot 4.2.0 (Java 21 LTS target, runs on JDK 23+) project template with Maven Wrapper, profile-based configuration, CORS setup, standardized API response envelope, global exception handling, and tests.

## Prerequisites

- **JDK 21+** (JDK 23 is already installed at `C:\Program Files\Java\jdk-23`).
- `JAVA_HOME` set to your JDK directory.
- No global Maven installation is required (`mvnw.cmd` / `mvnw` are included).

### Set `JAVA_HOME` (PowerShell, current session)

```powershell
$env:JAVA_HOME = "C:\Program Files\Java\jdk-23"
```

## Quick Start

```powershell
# Run tests
.\mvnw.cmd test

# Start the application (http://localhost:8080)
.\mvnw.cmd spring-boot:run

# Build an executable JAR
.\mvnw.cmd clean package
java -jar target/app-0.0.1-SNAPSHOT.jar
```

On macOS/Linux:

```bash
chmod +x mvnw
./mvnw test
./mvnw spring-boot:run
```

## Verify the Endpoint

```powershell
Invoke-RestMethod http://localhost:8080/api/v1/health
```

Example response:

```json
{
  "success": true,
  "message": "Service is running",
  "data": {
    "status": "UP",
    "service": "app"
  },
  "timestamp": "2026-12-22T00:00:00Z"
}
```

## Project Structure

```text
├── .env.example
├── .gitignore
├── .mvn/wrapper/maven-wrapper.properties
├── mvnw / mvnw.cmd
├── pom.xml
└── src/
    ├── main/
    │   ├── java/com/example/app/
    │   │   ├── Application.java
    │   │   ├── config/WebConfig.java
    │   │   ├── controller/HealthController.java
    │   │   ├── dto/ApiResponse.java
    │   │   ├── exception/
    │   │   │   ├── GlobalExceptionHandler.java
    │   │   │   └── ResourceNotFoundException.java
    │   │   ├── model/
    │   │   ├── repository/
    │   │   └── service/
    │   └── resources/
    │       ├── application.yml
    │       ├── application-dev.yml
    │       ├── application-prod.yml
    │       ├── static/
    │       └── templates/
    └── test/
        ├── java/com/example/app/
        │   ├── ApplicationTests.java
        │   └── controller/HealthControllerTest.java
        └── resources/application-test.yml
```

## Customizing for Your Project

1. **Rename coordinates**: update `groupId`, `artifactId`, `name`, and `description` in `pom.xml`, plus `spring.application.name` in `src/main/resources/application.yml`.
2. **Rename base package**: refactor `com.example.app` to your package (e.g. `com.yourorg.yourapp`).
3. **Add dependencies**: uncomment optional starters (Validation, Actuator, Data JPA, H2, PostgreSQL, Security, Lombok) in `pom.xml` once you're ready to pull them from Maven Central.
4. **Environment overrides**: see `.env.example` for `SPRING_PROFILES_ACTIVE`, `SERVER_PORT`, and `CORS_ALLOWED_ORIGINS`.
5. **Java version**: `pom.xml` targets Java `21` (LTS); bump `<java.version>` to `23` if you want Java 23 language features.
