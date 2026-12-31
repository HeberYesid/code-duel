# Code Duel · Retos de programación en tiempo real

[Read in English](README.en.md)

Dos participantes se emparejan para resolver un reto. El backend de Spring Boot separa la búsqueda de rival del ciclo de vida del duelo.

[Emparejamiento](backend/src/main/java/com/codeduel/backend/service/MatchmakingService.java) · [Estado del duelo](backend/src/main/java/com/codeduel/backend/service/DuelService.java)

**Solo para pruebas locales con código de confianza.** El ejecutor actual inicia Python directamente en el equipo anfitrión. No expongas el envío de soluciones a Internet.

[Estado del aislamiento del ejecutor](plans/001-ejecucion-segura-y-demo.md) · [Implementación actual](backend/src/main/java/com/codeduel/backend/service/CodeExecutionService.java)

## Arquitectura actual

```mermaid
flowchart LR
    UI["JavaScript y Monaco"] -->|"REST y WebSocket STOMP"| API["Spring Boot"]
    API --> MATCH["Emparejamiento"]
    MATCH --> DUEL["Estado y eventos del duelo"]
    API --> PRACTICE["Envíos de práctica"]
    DUEL --> EXEC["CodeExecutionService"]
    PRACTICE --> EXEC
    EXEC --> HOST["Proceso Python en el anfitrión"]
    API --> DB["PostgreSQL y Flyway"]
```

El monolito Spring Boot agrupa autenticación, retos, emparejamiento, duelos y persistencia. El cliente estático usa REST para peticiones y STOMP para recibir eventos del duelo. Docker Compose levanta PostgreSQL. El [diseño del ejecutor en Docker](docs/docker_code_execution.md) describe un trabajo pendiente.

## 📚 Documentación

Para seguir un duelo de principio a fin, empieza por el diseño general y continúa con la API y el cliente. El documento sobre Docker describe el aislamiento previsto.

- [Arquitectura General](docs/arquitectura.md): Visión global del sistema, monolito modular y decisiones de diseño.
- [Backend (Spring Boot)](docs/backend.md): Detalles de la API REST, seguridad JWT, manejo de errores y estructura de paquetes.
- [Frontend (Vanilla JS)](docs/frontend.md): Organización por módulos, inyección de dependencias manual y Monaco Editor.
- [Diseño del motor de ejecución (Docker)](docs/docker_code_execution.md): Arquitectura prevista para el aislamiento; no describe el runner activo.

## 🚀 Cómo Empezar

Requisitos locales: JDK 17 (versión objetivo del `pom.xml`), Maven y Docker con Compose para PostgreSQL. Para las pruebas con código propio y de confianza, el runner actual necesita `python3` o `python` en el `PATH` del backend.

1. **Base de Datos:**
   Asegúrate de tener Docker instalado y levanta la base de datos PostgreSQL:
   ```bash
   docker compose up -d postgres
   ```

2. **Backend:**
   Navega a la carpeta `backend` y ejecuta el proyecto Spring Boot (las migraciones de Flyway crearán las tablas automáticamente):
   ```bash
   cd backend
   mvn spring-boot:run "-Dspring-boot.run.arguments=--server.address=127.0.0.1"
   ```

3. **Frontend:** En otra terminal, sirve el cliente estático con Python 3.
   ```bash
   cd frontend
   python -m http.server 3000 --bind 127.0.0.1
   ```

Abre `http://localhost:3000`. Usa `python3` si ese es el nombre del binario en tu equipo. El cliente espera la API en el puerto 8080. Mantén el puerto 5432 de PostgreSQL en una red de confianza. Al terminar, ejecuta `docker compose stop postgres` desde la raíz.

## Pruebas y CI

Desde `backend/` ejecuta `mvn test` o `mvn package`. Las [pruebas](backend/src/test/java/com/codeduel/backend) cubren servicios, JWT e integración de controladores. El [perfil de pruebas](backend/src/test/resources/application.yml) usa H2 y desactiva Flyway. Las migraciones de PostgreSQL y el aislamiento de la ejecución quedan fuera de esa cobertura. El repositorio no tiene un flujo de GitHub Actions.

## 🛠️ Stack Tecnológico

- **Backend:** Java 17, Spring Boot 3.2.5, Spring Security (JWT), Spring Data JPA, Flyway.
- **Frontend:** HTML5, CSS3, JavaScript (Vanilla ES6+), Monaco Editor.
- **Infraestructura:** Docker para PostgreSQL. El ejecutor Python actual no está aislado.
