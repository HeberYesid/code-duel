# Code Duel · Retos de programación en tiempo real

Dos participantes se emparejan para resolver un reto. El backend de Spring Boot separa la búsqueda de rival del ciclo de vida del duelo.

[Emparejamiento](backend/src/main/java/com/codeduel/backend/service/MatchmakingService.java) · [Estado del duelo](backend/src/main/java/com/codeduel/backend/service/DuelService.java)

**Solo para pruebas locales con código de confianza.** El ejecutor actual inicia Python directamente en el equipo anfitrión. No expongas el envío de soluciones a Internet.

[Estado del aislamiento del ejecutor](plans/001-ejecucion-segura-y-demo.md) · [Implementación actual](backend/src/main/java/com/codeduel/backend/service/CodeExecutionService.java)

## 📚 Documentación

Para seguir un duelo de principio a fin, empieza por el diseño general y continúa con la API y el cliente. El documento sobre Docker describe el aislamiento previsto.

- [Arquitectura General](docs/arquitectura.md): Visión global del sistema, monolito modular y decisiones de diseño.
- [Backend (Spring Boot)](docs/backend.md): Detalles de la API REST, seguridad JWT, manejo de errores y estructura de paquetes.
- [Frontend (Vanilla JS)](docs/frontend.md): Organización por módulos, inyección de dependencias manual y Monaco Editor.
- [Diseño del motor de ejecución (Docker)](docs/docker_code_execution.md): Arquitectura prevista para el aislamiento; no describe el runner activo.

## 🚀 Cómo Empezar

Requisitos locales: JDK 17 (versión objetivo del `pom.xml`), Maven y Docker con Compose para PostgreSQL. El ejemplo del frontend usa Node.js con `npx`; Live Server es una alternativa. Para las pruebas con código propio y de confianza, el runner actual necesita `python3` o `python` en el `PATH` del backend.

1. **Base de Datos:**
   Asegúrate de tener Docker instalado y levanta la base de datos PostgreSQL:
   ```bash
   docker-compose up -d postgres
   ```

2. **Backend:**
   Navega a la carpeta `backend` y ejecuta el proyecto Spring Boot (las migraciones de Flyway crearán las tablas automáticamente):
   ```bash
   cd backend
   mvn spring-boot:run
   ```

3. **Frontend:**
   Desde la raíz, en otra terminal, sirve `frontend` y abre `http://localhost:3000`, uno de los orígenes que admite la configuración local del backend:
   ```bash
   cd frontend
   npx serve . --listen 3000
   ```
   Si usas Live Server, abre `http://localhost:5500` o `http://127.0.0.1:5500`.

## 🛠️ Stack Tecnológico

- **Backend:** Java 17, Spring Boot 3.2.5, Spring Security (JWT), Spring Data JPA, Flyway.
- **Frontend:** HTML5, CSS3, JavaScript (Vanilla ES6+), Monaco Editor.
- **Infraestructura:** Docker para PostgreSQL. El ejecutor Python actual no está aislado.
