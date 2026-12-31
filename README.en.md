# Code Duel

[Leer en español](README.md)

**Use locally with trusted Python code only.** The Spring Boot service starts Python on the host with the backend user's permissions. Keep the application on your own machine.

Two players queue for a coding challenge, submit solutions and receive live duel updates. The prototype also includes practice challenges and a leaderboard.

## Run locally

Use JDK 17, Maven, Docker Compose for PostgreSQL, and Python on the backend's PATH. In the repository root, start the database.

```bash
docker compose up -d postgres
```

In a second terminal, start the backend on loopback. Flyway applies the application schema.

```bash
cd backend
mvn spring-boot:run "-Dspring-boot.run.arguments=--server.address=127.0.0.1"
```

In another terminal, serve the frontend on loopback with Python 3.

```bash
cd frontend
python -m http.server 3000 --bind 127.0.0.1
```

Open `http://localhost:3000`. Use `python3` instead of `python` if that is the name on your system. The client expects the API on port 8080. Use Compose on a trusted machine and keep port 5432 private. Stop the database afterward with `docker compose stop postgres` from the root.

## Architecture and decisions

```mermaid
flowchart LR
    UI["Vanilla JS and Monaco"] -->|"REST and STOMP WebSocket"| API["Spring Boot"]
    API --> MATCH["Matchmaking"]
    MATCH --> DUEL["Duel state and live updates"]
    API --> PRACTICE["Practice submissions"]
    DUEL --> EXEC["CodeExecutionService"]
    PRACTICE --> EXEC
    EXEC --> HOST["Python process on host"]
    API --> DB["PostgreSQL and Flyway"]
```

- [Matchmaking](backend/src/main/java/com/codeduel/backend/service/MatchmakingService.java) pairs players. [DuelService](backend/src/main/java/com/codeduel/backend/service/DuelService.java) coordinates the active match and sends progress events.
- The backend keeps authentication, matchmaking, duels, and persistence in one Spring Boot process. Static browser modules use REST for requests and STOMP for live messages.
- [CodeExecutionService](backend/src/main/java/com/codeduel/backend/service/CodeExecutionService.java) runs trusted solutions on the host. The [Docker execution design](docs/docker_code_execution.md) describes planned isolation. Docker Compose provides the local database.

## Tests and CI

From `backend/`, run `mvn test` or `mvn package`. The [test sources](backend/src/test/java/com/codeduel/backend) cover services, JWT, and controller integration. The [test configuration](backend/src/test/resources/application.yml) uses H2 and disables Flyway. These tests leave PostgreSQL migrations and execution isolation outside their scope. There is no GitHub Actions workflow in this repository.
