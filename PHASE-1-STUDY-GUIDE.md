# Phase 1 Study Guide — Spring Boot Fundamentals (Day-Wise: Basic → Advanced)

A complete, interview-ready breakdown of **Phase 1**, split into **6 focused days** (~60–90 minutes/day). Nothing is skipped. Work through each day in order and write the lab code **yourself** in this project before checking the boxes.

> **Your workspace files used in Phase 1:**
> - `pom.xml`
> - `src/main/java/com/example/app/Application.java`
> - `src/main/java/com/example/app/HelloController.java`
> - `src/main/resources/application.properties`
> - `src/test/java/com/example/app/ApplicationTests.java`

---

## Roadmap Overview

| Part | Level | Day | Focus |
| :--- | :--- | :--- | :--- |
| **Part 1** | Basic | **Day 1** | Spring Framework vs. Spring Boot, Maven, `pom.xml`, Starters & Fat JAR |
| **Part 2** | Basic | **Day 2** | `Application.java`, `@SpringBootApplication`, Component Scan, `ApplicationContext` & `ApplicationTests` |
| **Part 3** | Intermediate | **Day 3** | `@RestController` vs. `@Controller`, Routing, `@RequestParam`, `@PathVariable` & HTTP Status Codes |
| **Part 4** | Intermediate | **Day 4** | Embedded Tomcat, `DispatcherServlet`, Exact HTTP Request Lifecycle & MVC vs. WebFlux |
| **Part 5** | Advanced | **Day 5** | Auto-Configuration Internals, `@Conditional*`, Singleton Scope & Thread Safety Traps |
| **Part 6** | Advanced | **Day 6** | Externalized Config, Property Precedence, Logging (SLF4J/Logback) & Mock Interview |

---

## Part 1 — Basic

### Day 1: Spring Framework vs. Spring Boot, Maven & Project Anatomy
**Goal:** Understand *why* Spring Boot exists and what every line in your `pom.xml` does.  
**Time:** ~60 minutes

#### Theory to Master
1. **Spring Framework vs. Spring Boot**
   - **Spring Framework** is the core library (IoC, DI, AOP, Web MVC, Data, Security). Historically, configuring plain Spring required heavy XML/Java config, manual JAR version matching, and deploying into a separately installed web server.
   - **Spring Boot** does **not** replace Spring Framework—it sits **on top of it** and automates setup via 5 pillars:
     1. **Starter Dependencies**
     2. **Auto-Configuration**
     3. **Embedded Servlet Container** (Tomcat)
     4. **Opinionated Defaults** (port `8080`, UTF-8, Jackson JSON, SLF4J/Logback)
     5. **Production-Ready Features** (externalized config, executable JARs, Actuator later)

2. **How Maven & `pom.xml` Work**
   - **Parent POM (`spring-boot-starter-parent`):** Inherits Maven's **Bill of Materials (BOM)** (`spring-boot-dependencies`). That is why your `<dependency>` tags omit `<version>`—Spring Boot guarantees compatible versions. It also sets default Java encoding, compiler flags, and plugin configuration.
   - **Starter Dependencies:** One starter pulls in dozens of **transitive dependencies**. Example: `spring-boot-starter-webmvc` brings Spring Core, Spring MVC, embedded Tomcat, Jackson, logging, and auto-configuration.
     - *Version detail for interviews:* In **Spring Boot 3.x**, the web starter was `spring-boot-starter-web`. In **Spring Boot 4.x** (your local version: `4.2.0`), starters were modularized into `spring-boot-starter-webmvc`.
   - **Dependency Scopes:**
     - `compile` (default) — available everywhere and bundled in the final app.
     - `test` (e.g., `spring-boot-starter-webmvc-test`) — available only during test compilation/execution, never packaged in production.
     - `runtime` — not needed to compile, needed when running (e.g., database drivers later).
     - `provided` — supplied by the runtime environment (common with traditional WAR deployments).
   - **Maven Wrapper (`mvnw.cmd` / `mvnw`):** Uses `.mvn/wrapper/maven-wrapper.properties` so every developer builds with the exact same Maven version—no global Maven install required.

3. **Core Maven Lifecycle / Commands**
   - `compile` → compiles `src/main/java` into `target/classes`.
   - `test` → compiles and runs `src/test/java`.
   - `package` → creates the runnable JAR in `target/`.
   - `spring-boot:run` → compiles and starts the app directly without packaging a JAR first.

4. **Executable Fat JAR (Uber JAR) vs. Traditional WAR**
   - **WAR:** Contains only your app + dependencies; must be deployed *into* an external Tomcat server.
   - **Spring Boot Fat JAR:** Packaged by `spring-boot-maven-plugin`; contains your code + all dependency JARs + **embedded Tomcat** inside a single `.jar` runnable via `java -jar`.

#### Interview Traps
- *"Does Spring Boot replace Spring Framework?"* → **No.** It bootstraps and auto-configures Spring Framework.
- *"Why are there no `<version>` tags on Spring starters in `pom.xml`?"* → Managed by `spring-boot-starter-parent` / BOM.
- *"Can you build a WAR with Spring Boot?"* → Yes, by changing `<packaging>war</packaging>`, excluding embedded Tomcat (`provided` scope), and extending `SpringBootServletInitializer`.

#### Hands-On Lab (Day 1)
- [ ] Open `pom.xml` and explain every XML tag in plain English.
- [ ] Run `.\mvnw.cmd -o dependency:tree` (or inspect `target/` after `.\mvnw.cmd -o package` if online plugins allow) — if offline, inspect `src/` vs `target/classes` after running `.\mvnw.cmd -o test`.
- [ ] Verify you can start the app with `.\mvnw.cmd spring-boot:run` and hit `http://localhost:8080/hello`.
- [ ] Stop the server cleanly with `Ctrl + C`.

#### Check Yourself
1. Explain the difference between Spring Framework and Spring Boot in 2 sentences.
2. What is a transitive dependency? Give one example pulled by `spring-boot-starter-webmvc`.
3. Why is `spring-boot-starter-webmvc-test` marked `<scope>test</scope>`?
4. What is the difference between a Fat JAR and a WAR?

---

### Day 2: `Application.java`, `@SpringBootApplication` & the IoC Container
**Goal:** Understand how Spring Boot starts up, finds your classes, creates objects (Beans), and what `ApplicationTests.java` actually verifies.  
**Time:** ~60 minutes

#### Theory to Master
1. **What `SpringApplication.run(Application.class, args)` Does**
   1. Detects application type (here: Servlet-based Spring MVC web app).
   2. Loads environment properties (`application.properties`, env vars, CLI args).
   3. Creates the **`ApplicationContext`** (Spring's IoC Container).
   4. Executes `@ComponentScan` and `@EnableAutoConfiguration`.
   5. Creates and wires **Beans** (objects managed by Spring).
   6. Starts **embedded Tomcat** on the configured port (`8080`).
   7. Registers **`DispatcherServlet`** so HTTP requests can arrive.
   - *Detail:* `run(...)` returns a `ConfigurableApplicationContext`—you can inspect every bean registered in the container from `main`.

2. **The 3 Annotations Inside `@SpringBootApplication`**
   - **`@SpringBootConfiguration`** — specialized form of `@Configuration`; marks the main class as a source of bean definitions (`@Bean` methods).
   - **`@EnableAutoConfiguration`** — tells Spring Boot to scan the classpath and automatically register default beans (Tomcat, Jackson, `DispatcherServlet`, etc.).
   - **`@ComponentScan`** — scans the **package of `Application.java` (`com.example.app`) and all sub-packages beneath it** for stereotype annotations:
     - `@Component` (generic bean)
     - `@RestController` / `@Controller` (web layer)
     - `@Service` (business logic layer)
     - `@Repository` (data access layer + exception translation)
     - `@Configuration` (bean configuration class)

3. **BeanFactory vs. ApplicationContext** *(Classic Interview Question)*
   - **`BeanFactory`:** basic container with lazy bean initialization and minimal features.
   - **`ApplicationContext`:** extends `BeanFactory` with **eager initialization of singletons at startup**, event publishing, internationalization (i18n), AOP integration, and environment/property resolution. Spring Boot always uses `ApplicationContext`.

4. **What `ApplicationTests.java` Actually Does**
   - `@SpringBootTest` starts the **full** `ApplicationContext` just like `main(...)` does.
   - Even an empty `contextLoads()` test is valuable: it fails if there is a missing dependency, bad property, ambiguous route mapping, or broken bean wiring.

#### Interview Traps
- *"What happens if you place `HelloController` in package `com.other` instead of `com.example.app`?"* → `@ComponentScan` misses it → app starts fine, but calling `/hello` returns **`404 Not Found`**. Fix: move it under `com.example.app.*` (best practice) or widen `scanBasePackages`.
- *"Why should `Application.java` live in the root package (`com.example.app`)?"* → Because `@ComponentScan` only scans **downward** into sub-packages, never sideways or upward.

#### Hands-On Lab (Day 2)
- [ ] Temporarily print the bean count from `SpringApplication.run(...)` using `ctx.getBeanDefinitionCount()` and confirm `helloController` is in `ctx.getBeanDefinitionNames()`.
- [ ] Intentionally test the trap: move a test controller into a sibling package (e.g., `com.outside.TestController`), hit its URL, observe the `404`, then move it back under `com.example.app`.
- [ ] Run `.\mvnw.cmd -o test` and verify `ApplicationTests` passes.
- [ ] Remove any temporary print statements after experimenting so `Application.java` stays clean.

#### Check Yourself
1. Name the 3 annotations combined in `@SpringBootApplication` and what each does.
2. What is the difference between `BeanFactory` and `ApplicationContext`?
3. Why does placing a controller outside the base package cause `404` instead of a compile error?
4. What does an empty `contextLoads()` test in `ApplicationTests.java` actually verify?

---

## Part 2 — Intermediate

### Day 3: Controllers, Routing, Parameters & HTTP Status Codes
**Goal:** Master everything inside `HelloController.java` and how HTTP maps onto Java methods.  
**Time:** ~75–90 minutes

#### Theory to Master
1. **`@Controller` vs. `@RestController`** *(Asked in ~90% of interviews)*
   - **`@Controller`:** Traditional MVC. Return value is treated as a **view/template name** (e.g., `"home"` → `home.html` via a `ViewResolver`).
   - **`@RestController`:** Literally `@Controller` + **`@ResponseBody`**. Every method's return value is written **directly to the HTTP response body** (plain text or JSON via `HttpMessageConverter`).

2. **`@RequestMapping` vs. Composed Mapping Annotations**
   - `@GetMapping("/hello")` is shorthand for `@RequestMapping(value = "/hello", method = RequestMethod.GET)`.
   - Same pattern: `@PostMapping`, `@PutMapping`, `@PatchMapping`, `@DeleteMapping`.
   - Class-level `@RequestMapping("/api")` prefixes **every** endpoint inside that controller.

3. **Query Parameters (`@RequestParam`) vs. Path Variables (`@PathVariable`)**
   - **`@RequestParam`** — e.g., `/greet?name=Adi&role=dev`
     - Used for **filtering, sorting, searching, pagination, optional parameters**.
     - Default is `required = true` (omitting it causes **`400 Bad Request`**).
     - Common attributes: `required = false`, `defaultValue = "World"`, `name`/`value`.
   - **`@PathVariable`** — e.g., `/greet/Adi`
     - Used to **identify a specific resource** in the URL hierarchy.
     - Parameter name must match `{placeholder}` in the path (or specify `@PathVariable("id")`).
   - **Type Conversion:** Spring automatically converts query/path strings to `int`, `long`, `boolean`, `UUID`, etc. Passing `"abc"` for an `int` fails conversion → **`400 Bad Request`**.

4. **HTTP Fundamentals Tied to Phase 1**
   - **Request anatomy:** Method (`GET`), Path (`/greet/Adi`), Query String (`?lang=en`), Headers (`Accept`, `Content-Type`), Body (empty for `GET`).
   - **Response anatomy:** Status Line (`200 OK`), Headers (`Content-Type: text/plain;charset=UTF-8`), Body (`Hello, Spring Boot!`).
   - **Safe vs. Idempotent:**
     - `GET` is **safe** (must not change server state) and **idempotent** (calling it 10 times has the same effect as calling it once).
   - **Essential Phase 1 Status Codes:**
     - **`200 OK`** — request succeeded.
     - **`400 Bad Request`** — client sent bad/missing input (missing required `@RequestParam`, invalid type).
     - **`404 Not Found`** — no matching URL route (or controller not scanned).
     - **`405 Method Not Allowed`** — URL exists, but wrong HTTP verb (e.g., `POST /hello` when only `@GetMapping("/hello")` exists).
     - **`500 Internal Server Error`** — unhandled exception inside your server code.

#### Interview Traps
- **Ambiguous Mapping:** Two methods with the exact same HTTP method + path (e.g., two `@GetMapping("/hello")`) cause startup failure: `IllegalStateException: Ambiguous mapping`.
- **Returning `null` from a `@RestController` method:** Still returns `200 OK` with an empty body (not `404`!).
- **Trailing slash behavior (Spring Boot 3+/4+):** `/hello` and `/hello/` are **no longer matched identically** by default (trailing-slash matching was deprecated/disabled).

#### Hands-On Lab (Day 3)
- [ ] In `HelloController.java`, add `GET /greet` with `@RequestParam(defaultValue = "World")`. Test `/greet` and `/greet?name=Adi`.
- [ ] Add `GET /greet/{name}` using `@PathVariable`.
- [ ] Add `GET /add` accepting two `int` query params (`a` and `b`) and returning their sum.
- [ ] Intentionally trigger and observe each status code using a browser or PowerShell (`Invoke-WebRequest`):
  - `200` → valid `/add?a=2&b=3`
  - `400` → `/add?a=2` (missing `b`) and `/add?a=abc&b=3` (wrong type)
  - `404` → `/does-not-exist`
  - `405` → `Invoke-WebRequest -Method POST http://localhost:8080/hello`
- [ ] Add `@RequestMapping("/api")` at the class level and confirm `/hello` is now `404` while `/api/hello` is `200`.

#### Check Yourself
1. What is the exact difference between `@Controller` and `@RestController`?
2. When should you design an endpoint with `@PathVariable` vs. `@RequestParam`?
3. What happens at startup if two methods share `@GetMapping("/api/test")`?
4. Give one concrete way to trigger `400`, `404`, and `405` on your own controller.

---

### Day 4: Embedded Server & Exact HTTP Request Lifecycle
**Goal:** Be able to draw and narrate what happens under the hood from TCP socket to JSON/text response.  
**Time:** ~60 minutes

#### Theory to Master
1. **Embedded Servlet Container**
   - Default in `spring-boot-starter-webmvc`: **Apache Tomcat**.
   - Alternatives: **Jetty** or **Undertow** (swapped by excluding Tomcat starter and adding the alternative starter).
   - **Why it matters:** No separate server installation, simpler Docker containers, version compatibility managed by Spring Boot.

2. **Exact Step-by-Step Request Flow (`GET /api/hello`)**
   ```text
   Client (HTTP GET /api/hello)
      │
      ▼
   1. Embedded Tomcat (accepts TCP connection on port 8080, picks a worker thread)
      │
      ▼
   2. Servlet Filters (character encoding, logging, CORS, Spring Security later)
      │
      ▼
   3. DispatcherServlet  ← Front Controller Pattern (single entry point)
      │
      ├── 4. HandlerMapping → finds matching method: HelloController.hello()
      ├── 5. HandlerAdapter → resolves params (@RequestParam, @PathVariable) & invokes method
      └── 6. HttpMessageConverter → serializes return value:
               • String → text/plain (StringHttpMessageConverter)
               • Java object / record / Map → application/json (Jackson converter)
      │
      ▼
   7. Response written back through Filters → Tomcat → HTTP 200 OK to Client
   ```

3. **Key Architectural Patterns Behind This Flow**
   - **Front Controller Pattern:** `DispatcherServlet` centralizes routing, argument binding, exception handling, and response conversion instead of writing one Servlet per URL.
   - **Filter vs. Interceptor (preview for interviews!):**
     - **Servlet Filter** lives in the **Servlet Container layer** (runs *before* `DispatcherServlet`—ideal for encoding, CORS, auth/JWT filters).
     - **HandlerInterceptor** lives in the **Spring MVC layer** (runs *inside* `DispatcherServlet`, right before/after controller execution—knows which controller method is called).

4. **Content Negotiation & `HttpMessageConverter`**
   - When you return a Java `record` or `Map` from a `@RestController`, Spring checks the client's `Accept` header and picks Jackson to write `Content-Type: application/json`.
   - When you return a `String`, it picks `StringHttpMessageConverter` and writes `text/plain`.

5. **Spring MVC vs. Spring WebFlux** *(Common Architecture Question)*
   - **Spring MVC:** **Blocking, thread-per-request** model on Tomcat (Servlet API). Best fit for standard CRUD/database/business apps.
   - **Spring WebFlux:** **Non-blocking, event-loop** reactive model on Netty. Best fit for high-concurrency streaming or proxy/I/O-heavy gateways—adds significant complexity.

#### Interview Traps
- *"If Tomcat runs out of worker threads because every request blocks on a slow call, what happens?"* → New requests queue up (up to `accept-count`) and eventually time out / get rejected. (This is also why external HTTP/AI calls must never hold DB connections open!)
- *"What handles JSON conversion in Spring Boot?"* → **Jackson** via `HttpMessageConverter` (note: Spring Boot 4.x migrated from Jackson 2 `com.fasterxml.jackson.*` to **Jackson 3 `tools.jackson.*`**).

#### Hands-On Lab (Day 4)
- [ ] Add a `GET /api/info` endpoint returning a Java `Map.of("app", "demo", "status", "ok")` (or a tiny Java `record`) and inspect the response `Content-Type` header using `Invoke-WebRequest http://localhost:8080/api/info` or browser DevTools → Network tab.
- [ ] Compare the `Content-Type` header of `/api/hello` (`text/plain`) vs `/api/info` (`application/json`).
- [ ] On paper (without looking), draw the 7-step flow from Browser → Tomcat → Filters → `DispatcherServlet` → `HandlerMapping` → `HandlerAdapter` → `HttpMessageConverter` → Response.

#### Check Yourself
1. What design pattern does `DispatcherServlet` implement, and why?
2. What is the difference between a Servlet `Filter` and a Spring `HandlerInterceptor`?
3. Which component turns your returned Java object into JSON?
4. When would you choose Spring MVC over Spring WebFlux (and vice versa)?

---

## Part 3 — Advanced

### Day 5: Auto-Configuration Internals, Conditional Beans & Thread Safety
**Goal:** Move beyond "Spring Boot is magic" and explain *how* the framework behaves internally under concurrency.  
**Time:** ~75 minutes

#### Theory to Master
1. **How Auto-Configuration Works Under the Hood**
   - Spring Boot reads candidate auto-configuration class names from:
     - **`META-INF/spring/org.springframework.boot.autoconfigure.AutoConfiguration.imports`** (Spring Boot **3.x & 4.x**).
     - *(Legacy interview trivia: Spring Boot **2.x** used `META-INF/spring.factories`.)*
   - Every auto-configuration class uses **Conditional Annotations** to decide whether to activate:
     - `@ConditionalOnClass` — activates only if a specified class exists on the classpath (e.g., Tomcat, Jackson, PostgreSQL driver).
     - `@ConditionalOnMissingClass` — activates if a class is *absent*.
     - `@ConditionalOnBean` / **`@ConditionalOnMissingBean`** — `@ConditionalOnMissingBean` is how **your custom `@Bean` cleanly overrides Spring Boot's default**!
     - `@ConditionalOnProperty` — activates based on a key/value in `application.properties`.
     - `@ConditionalOnWebApplication` — activates only in web apps (not CLI batch apps).

2. **How to Debug Auto-Configuration**
   - Run with `--debug` (or add `debug=true` in `application.properties`).
   - Spring prints the **Conditions Evaluation Report** split into:
     - **Positive matches** (auto-configurations that activated and why).
     - **Negative matches** (candidates that were skipped and why).
   - You can also disable a specific auto-configuration class with `@SpringBootApplication(exclude = { ... })` or `spring.autoconfigure.exclude`.

3. **Bean Scopes & Controller Thread Safety** *(Critical Senior-Level Trap!)*
   - Default scope of every Spring bean (including `@RestController`, `@Service`, `@Repository`) is **`singleton`**: **one single instance per `ApplicationContext`**, shared by **all** concurrent HTTP request threads.
   - Other web-relevant scopes to know by name: `prototype` (new instance every time requested), `request` (one per HTTP request), `session` (one per HTTP session).
   - **Why mutable fields inside a controller break in production:**
     - Suppose `HelloController` has `private String lastUser;`.
     - Thread A (User Alice) writes `lastUser = "Alice"`, Thread B (User Bob) overwrites `lastUser = "Bob"`, Thread A reads `lastUser` → **Alice sees Bob's data!** (Race condition + security leak.)
   - **Rule:** Keep controllers **stateless**. Use method parameters and local variables only.

#### Interview Traps
- *"Spring singleton vs. GoF Singleton pattern?"* → **GoF Singleton** = one instance per **JVM / ClassLoader**. **Spring Singleton** = one instance per **`ApplicationContext`** (you could technically have two instances if you created two contexts).
- *"How do you override a Spring Boot auto-configured bean?"* → Define your own `@Bean` of that type; Boot's `@ConditionalOnMissingBean` backs off automatically.
- *"What if a controller has an `int counter = 0;` field incremented on every request?"* → Not thread-safe (`counter++` is not atomic → lost updates). Use `AtomicInteger` only if genuinely shared, or better yet, keep controllers stateless.

#### Hands-On Lab (Day 5)
- [ ] Run your app with debug report enabled (`.\mvnw.cmd spring-boot:run "-Dspring-boot.run.arguments=--debug"`) or temporarily set `debug=true` in `application.properties`.
- [ ] Find **one positive match** (e.g., Tomcat or DispatcherServlet) and **one negative match** in the console output—read the exact `@ConditionalOn...` reason.
- [ ] Remove `debug=true` when done.
- [ ] (Conceptual check) Print `this.hashCode()` inside a controller method and hit `/api/hello` twice in a row—observe it's the **same object instance** serving both requests!

#### Check Yourself
1. Where does Spring Boot 3.x/4.x list its auto-configuration classes (vs. Boot 2.x)?
2. Explain `@ConditionalOnClass` vs. `@ConditionalOnMissingBean`.
3. Why is storing per-user mutable state in a `@RestController` field a severe bug?
4. How does a Spring Singleton differ from a Gang-of-Four Singleton?

---

### Day 6: Externalized Configuration, Precedence, Logging & Mock Interview
**Goal:** Master configuration rules, logging basics, and pass a full Phase 1 interview without notes.  
**Time:** ~60–75 minutes

#### Theory to Master
1. **Externalized Configuration**
   - Hardcoding ports, DB URLs, or API keys in Java requires recompiling for every environment. Spring Boot externalizes them so the **exact same JAR** runs in dev, test, staging, and prod.
   - **`application.properties` vs. `application.yml`:** Identical features; `.properties` is flat `key=value`, `.yml` is indented/hierarchical (cleaner for nested configs). Avoid keeping both for the same profile in real projects (`.properties` wins on key conflicts!).
   - **`server.port=0`:** Binds to any random free OS port (widely used in automated integration tests to avoid port collisions).

2. **Property Override Precedence** *(Highest wins — Memorize Top 5!)*
   1. **Command-line arguments** (`--server.port=9090`)
   2. **OS Environment variables** (`SERVER_PORT=9090` — note relaxed binding!)
   3. **Profile-specific config** (`application-dev.properties` / `application-prod.properties`)
   4. **Default config file** (`application.properties`)
   5. **Hardcoded defaults** inside Spring Boot / `@Value("${prop:default}")`

   - **Relaxed Binding:** Spring Boot maps `SERVER_PORT`, `server-port`, `server_port`, and `server.port` to the same logical property automatically.

3. **Reading Properties in Code (Preview for Phase 2+)**
   - `@Value("${spring.application.name}")` — quick for 1–2 single values (supports fallback: `${app.greeting:Hello}`).
   - `@ConfigurationProperties(prefix = "app")` — type-safe, validated grouping for multiple related properties (preferred in production apps).

4. **Logging Fundamentals**
   - Spring Boot uses **SLF4J** (logging **facade/interface**) backed by **Logback** (default **implementation**).
   - **Why never use `System.out.println` in real apps:** no log levels, no timestamps, no thread names, no log rotation, cannot turn off in production, synchronous stdout contention.
   - **Log levels (most verbose → quietest):** `TRACE` → `DEBUG` → `INFO` *(default)* → `WARN` → `ERROR`.
   - Controlled via `logging.level.root=INFO` and per-package `logging.level.com.example.app=DEBUG`.

#### Hands-On Lab (Day 6)
- [ ] Override `server.port` using an **environment variable** (`$env:SERVER_PORT = "9091"`) without editing `application.properties`, start the app, and confirm it boots on `9091`.
- [ ] While `SERVER_PORT` is still `9091`, pass CLI arg `--server.port=9092` and confirm **CLI beats env var** (`9092`).
- [ ] Clear the env var (`Remove-Item Env:SERVER_PORT`).
- [ ] Add a custom property in `application.properties` (e.g., `app.greeting=Welcome`), inject it into `HelloController` with `@Value`, and return it from an endpoint.
- [ ] Replace any `System.out.println` you added during experiments with an SLF4J `Logger` (`LoggerFactory.getLogger(HelloController.class)`), and test `logging.level.com.example.app=DEBUG`.

---

## Final Phase 1 Mock Interview *(Answer Out Loud Without Looking!)*

You are ready for **Phase 2 (REST CRUD, DTOs, `ResponseEntity`)** when you can answer all 10 confidently in your own words:

1. What is the difference between Spring Framework and Spring Boot?
2. What do `spring-boot-starter-parent` and starter dependencies do in `pom.xml`?
3. What is the difference between a Spring Boot Fat JAR and a traditional WAR?
4. Name the 3 annotations inside `@SpringBootApplication` and what happens if a controller lives in a sibling package.
5. What is the difference between `BeanFactory` and `ApplicationContext`?
6. Explain the difference between `@Controller` and `@RestController`, and between `@RequestParam` and `@PathVariable`.
7. Trace a `GET /api/hello` request step-by-step through Tomcat, Filters, `DispatcherServlet`, `HandlerMapping`, `HandlerAdapter`, and `HttpMessageConverter`.
8. How does Spring Boot auto-configuration work internally, and how do you inspect or override it?
9. Why must controllers stay stateless (singleton scope + thread safety)?
10. List the property override precedence order from highest to lowest, and explain why SLF4J/Logback is used instead of `System.out.println`.

---

### Phase 1 Progress Tracker
- [ ] Day 1 — Spring vs. Boot, Maven, `pom.xml`, Fat JAR
- [ ] Day 2 — `Application.java`, `@SpringBootApplication`, Component Scan, `ApplicationContext`
- [ ] Day 3 — `@RestController`, Routing, `@RequestParam`, `@PathVariable`, Status Codes
- [ ] Day 4 — Tomcat, `DispatcherServlet`, Request Lifecycle, MVC vs. WebFlux
- [ ] Day 5 — Auto-Configuration Internals, `@Conditional*`, Thread Safety
- [ ] Day 6 — Externalized Config, Precedence, Logging & Mock Interview
