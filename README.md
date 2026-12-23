# Spring Boot Basics

Minimal Spring Boot **4.2.0** project for learning from scratch.

## Structure

```text
├── pom.xml
├── mvnw / mvnw.cmd
└── src/
    ├── main/
    │   ├── java/com/example/app/
    │   │   ├── Application.java       # Starts Spring Boot
    │   │   └── HelloController.java   # First REST endpoint (/hello)
    │   └── resources/
    │       └── application.properties # Basic config (name, port)
    └── test/
        └── java/com/example/app/
            └── ApplicationTests.java  # Checks that the app starts
```

## Run

```powershell
$env:JAVA_HOME = "C:\Program Files\Java\jdk-23"
.\mvnw.cmd spring-boot:run
```

Then open `http://localhost:8080/hello`.

## Test

```powershell
$env:JAVA_HOME = "C:\Program Files\Java\jdk-23"
.\mvnw.cmd test
```
