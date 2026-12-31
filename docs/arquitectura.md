# Arquitectura General de Code Duel

> **Estado actual:** el backend ejecuta Python directamente en el host. El documento del ejecutor en Docker describe el aislamiento previsto. Docker se usa para PostgreSQL en el arranque local. No expongas el envío de soluciones de terceros mientras no se cumpla el hito H2 del [plan de ejecución segura](../plans/001-ejecucion-segura-y-demo.md).

¡Acá no hacemos las cosas porque sí, hermano! Cada decisión tiene una base conceptual. 
Code Duel utiliza una arquitectura de **Monolito Modular** en el backend y una estructura de **SPA Ligera (Single Page Application)** escrita en Vanilla JS en el frontend.

## ¿Por qué un Monolito Modular?

Muchos se vuelven locos intentando meter microservicios desde el día uno sin entender los costos operativos. Nosotros elegimos un **Monolito Modular**. 
- **Simplicidad de despliegue:** Un solo `.jar` corre toda la API.
- **Baja latencia:** Los servicios Java se llaman dentro del mismo proceso.
- **Separación lógica:** Organizamos el código por dominio (Auth, Challenges, Submissions, Duels), de modo que si mañana necesitamos separar el motor de ejecución a un worker en Python, las fronteras ya están definidas en el código Java.

## Componentes del Sistema

1. **Frontend (Capa de Presentación):** Archivos estáticos que usan HTTP/REST y WebSocket con STOMP para recibir eventos del duelo.
2. **Backend (API + Orquestador):** La aplicación Spring Boot gestiona autenticación con JWT, retos, emparejamiento, duelos y envíos.
3. **Base de Datos Relacional (PostgreSQL):** Docker Compose levanta la base local. Flyway aplica las migraciones y JPA accede a los datos.
4. **Ejecutor local:** `CodeExecutionService` inicia Python en el equipo anfitrión para evaluar código propio y de confianza. Consulta el [diseño previsto en Docker](docker_code_execution.md) para el aislamiento pendiente.

## Diagrama del sistema actual

```mermaid
flowchart LR
    UI["Cliente web local"] -->|"REST y STOMP"| API["Spring Boot"]
    API --> DB["PostgreSQL"]
    API --> EXEC["CodeExecutionService"]
    EXEC --> PY["Python en el anfitrión"]
```

## Patrones Aplicados

- **Repository Pattern:** Para abstraer el acceso a datos.
- **Strategy Pattern (Futuro):** Para el motor de ejecución, permitiendo cambiar fácilmente de Python a Java, C++, etc.
- **Stateless Authentication:** JWT para evitar lidiar con la sincronización de estado de sesiones si escalamos horizontalmente.
