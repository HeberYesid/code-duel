# Code Duel - Plataforma de Duelos de Programación

¡Bienvenido a **Code Duel**! Una plataforma diseñada para aprender y competir resolviendo retos de programación en tiempo real. Este proyecto usa Vanilla JS, CSS puro y un backend modular en Spring Boot.

## Estado actual y limitación importante

El flujo de ejecución de código **todavía ejecuta Python directamente en el host** mediante `ProcessBuilder` (`backend/.../CodeExecutionService.java`). Aunque existen documentación y configuración relacionadas con Docker, el sandbox aislado aún no está completado. No expongas submissions a Internet ni presentes el proyecto como ejecución segura hasta terminar `plans/001-ejecucion-segura-y-demo.md`, especialmente H2.

## 📚 Documentación

Hemos preparado una documentación exhaustiva para que entiendas el **PORQUÉ** detrás de cada decisión, no solo el cómo. 
Si vas a tocar este código, primero lee y entiende los conceptos. La arquitectura es sagrada.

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

---
*Construido con pasión, enfoque en los fundamentos y cero magia negra.*
