# Code Duel

Plataforma de práctica para personas que aprenden a programar: muestra retos, organiza emparejamientos y representa el progreso de duelos. El backend es un monolito modular Spring Boot y la interfaz es JavaScript sin framework.

## Arquitectura y flujos

- [`frontend/index.html`](frontend/index.html) y [`js/app.js`](frontend/js/app.js) montan la experiencia. [`api.js`](frontend/js/api.js) lleva el tráfico REST; [`websocket.js`](frontend/js/websocket.js) es la entrada del canal en tiempo real. [`matchmaking.js`](frontend/js/matchmaking.js) y [`duel.js`](frontend/js/duel.js) actualizan la interfaz.
- [`BackendApplication.java`](backend/src/main/java/com/codeduel/backend/BackendApplication.java) arranca Spring. En el [paquete backend](backend/src/main/java/com/codeduel/backend/) los controladores reciben peticiones, los servicios aplican reglas y los repositorios acceden a PostgreSQL. Los DTO definen mensajes de entrada y salida; la configuración de WebSocket conecta el canal STOMP.
- **Emparejamiento:** el jugador entra a la espera desde el cliente. `MatchmakingController`, `MatchmakingService` y `WaitingRoom` resuelven el emparejamiento; `DuelService` gestiona la partida y el cliente recibe eventos para reflejar su estado. Retos, resultados y puntuación pertenecen al modelo persistente; el canal en tiempo real transporta eventos, no sustituye el historial.

## Arranque y límites

El [README](README.md) documenta Java 17, Maven, PostgreSQL mediante el servicio `postgres` de [`docker-compose.yml`](docker-compose.yml), `mvn spring-boot:run` desde `backend/` y un servidor estático para `frontend/`. Revisa [`application.yml`](backend/src/main/resources/application.yml) y [`config.js`](frontend/js/config.js) para alinear cliente y servidor. Flyway prepara el esquema.

**No exponer la evaluación al público:** aunque hay [documentación de Docker](docs/docker_code_execution.md), el servicio actual ejecuta Python en el host. La documentación del sandbox describe una dirección de diseño, no un aislamiento operativo. Consulta el [plan de ejecución segura](plans/001-ejecucion-segura-y-demo.md) antes de plantear una demo.

Orden de lectura: [arquitectura](docs/arquitectura.md) → `frontend/js/app.js` → `MatchmakingController` → `MatchmakingService` → `DuelService`.
