# Plan 001: asegurar la ejecución y publicar una demo técnica de Code Duel

> **Ejecución:** Este roadmap define hitos independientes. No exponer envío de código a Internet mientras el servicio ejecute procesos en el host. Antes de modificar código, comprobar drift con `git diff --stat 34a7546..HEAD` y `git status --short`; leer las pruebas y la configuración real. No inferir que un documento arquitectónico describe la implementación actual.

## Ficha y propósito

- **Prioridad:** P0 para el aislamiento; P1 para demo y documentación; P2 para otros lenguajes/frontend.
- **Esfuerzo:** 4–8 semanas parciales; **riesgo:** alto en el motor de ejecución.
- **Base de planificación:** `34a7546` (2026-09-28), repo `code-duel/`.
- **Resultado para CV:** demostrar duelos WebSocket y evaluación de código con límites operativos comprobados, tests y un diagrama fiel al despliegue; demo pública solo cuando el camino de ejecución esté aislado y controlado.

## Evidencia y diagnóstico

| Evidencia | Implicación |
|---|---|
| El README anterior presentaba contenedores efímeros Docker como operativos. El README actual y las guías de arquitectura y Docker advierten que el aislamiento es un diseño pendiente. | Mantener la advertencia hasta verificar el hito H2; el cambio documental no modifica el ejecutor. |
| `backend/src/main/java/com/codeduel/backend/service/CodeExecutionService.java:30-52,83-120` llama a `runPythonDirectly` mediante `ProcessBuilder` sobre el **host**; `:100-105` lee stdout/stderr antes de esperar con timeout. | Priorizar caracterización, detener exposición pública de submissions y diseñar runner aislado, límites de salida y terminación fiables. No añadir Java/JS/C++ antes de este trabajo. |
| `backend/src/main/java/com/codeduel/backend/service/SubmissionService.java:36-52` llama al motor desde el envío de práctica y `:63-70` persiste código y lenguaje. | El cambio del ejecutor debe mantener el contrato de resultados y revisar impacto en retención de código. |
| `backend/pom.xml:6-17,20-27` usa Spring Boot **3.2.5 / Java 17** (el README dice Java 21). | Verificar y corregir documentación/configuración antes de anunciar la versión. |
| `frontend/js/editor.js:23-27,53-56` usa Monaco en CDN y Python; `docs/arquitectura.md:4,15-16,49-51` elige Vanilla JS intencionalmente y llama futuro a Strategy multi-lenguaje. | Migración React/TS es un trabajo opcional con costo; priorizar un flujo funcional y medible. |
| `backend/src/main/java/com/codeduel/backend/config/WebSocketConfig.java:31-56` ya configura broker STOMP y autenticación de handshake. | El flujo competitivo requiere pruebas de reconexión y autorización, no inventar WebSocket desde cero. |
| `backend/src/test/` incluye tests de servicios y controladores; no hay `.github/workflows/` en la raíz. | Agregar CI que ejecute tests existentes y caracterización del runner. |

**Fronteras actuales:** `SubmissionController` → `SubmissionService` → `CodeExecutionService`, challenge/TestCase y `docker/runner.py`; mantener API y DTO `TestResultResponse` mientras se extrae el mecanismo de ejecución. No publicar detalles de casos privados en el cliente. El sistema se presenta como monolito modular (`docs/arquitectura.md:4-11`).

## Hitos de implementación y aceptación

### H1 — Baseline y verdad documental (semana 1)

1. Ejecutar `mvn test` y `mvn package` desde `backend/` con entorno preparado; registrar fallos por tests, base de datos o Docker. Revisar el perfil de pruebas H2/integración antes de afirmar que la suite cubre producción.
2. Crear pruebas de caracterización para `CodeExecutionService` y `SubmissionService` siguiendo `backend/src/test/java/com/codeduel/backend/service/ChallengeServiceTest.java` y `.../DuelServiceTest.java`: resultado aceptado/rechazado, fallo de runner, timeout, limpieza de temporales y contrato de resultado. Observar primero la prueba fallar ante la conducta a corregir.
3. Mantener `README.md`, `docs/docker_code_execution.md` y `docs/arquitectura.md` alineados con el mecanismo **actual** y la limitación de la demo hasta que H2 cierre. Mantener Java 17 y las versiones documentadas consistentes con `backend/pom.xml`.

**Salida:** baseline documentado, comportamiento caracterizado y docs sin atribuir aislamiento Docker al host. **STOP** si la suite requiere secretos externos no disponibles o si hay otros caminos de ejecución de código no detectados.

### H2 — Runner aislado con límites comprobables (semanas 2–4; bloqueo para release)

1. Diseñar una interfaz de ejecutor en `backend/.../service/` que conserve resultados/errores consumidos por `CodeExecutionService`; cambiar primero tests (RED) para verificar que el servicio no llama al Python del host. Mantener Python como único lenguaje en esta fase.
2. Sustituir `runPythonDirectly` por invocación a un runner aislado mediante un componente separado: imagen fijada, usuario sin privilegios, red deshabilitada, filesystem restringido, límites de CPU/memoria/procesos/tiempo/salida, directorio temporal con limpieza garantizada. No tratar el acceso irrestricto al socket del daemon Docker como aislamiento suficiente: definir qué proceso puede controlar el daemon y los permisos del host antes de abrir el servicio.
3. Leer stdout y stderr sin bloqueos, imponer timeout **antes** de una lectura ilimitada, terminar proceso y contenedor asociados al timeout, limitar concurrencia/cola y tamaño de envío. Registrar errores operativos sin volcar código del usuario ni resultados privados al log.
4. Añadir pruebas unitarias para parámetros del runner y tests de integración con Docker en entorno de prueba: salida correcta, error, timeout, salida excesiva, cleanup, límite de concurrencia y daemon no disponible. Fallar de forma cerrada si el sandbox no existe; no caer automáticamente en ejecución local.
5. Comparar el contrato HTTP y duelo antes/después; corregir guía de arquitectura y operación con comportamiento realmente observado. Revisar amenazas y permisos del host con una persona responsable antes de cualquier despliegue público.

**Salida:** ninguna ruta de submissions arranca Python del host, pruebas de contenedor y limpieza verdes, fallos del sandbox no ejecutan fallback inseguro. **STOP** si el entorno de despliegue no ofrece aislamiento apropiado o las pruebas de integración no pueden validar el runner; mantener la demo sin envío de código hasta resolverlo.

### H3 — CI, estabilidad en duelos y demo (semanas 4–6)

1. Añadir `.github/workflows/ci.yml` que instale Java 17, ejecute `mvn test` y `mvn package` en `backend/`, y separe integración Docker si el runner de CI puede ejecutarla. Confirmar en el propio workflow los gates críticos del sandbox antes de considerarlo listo para release.
2. Cubrir autenticación y cambio de estado de matchmaking/duelos en `backend/src/test/java/com/codeduel/backend/{service,controller}/`, y smoke real de dos usuarios conectados a `/ws` con cierre/reconexión. Revisar orígenes permitidos de `WebSocketConfig` para el dominio final y el tratamiento de fallos.
3. Preparar datos/challenges de demo sintéticos, límites de uso y ruta de recuperación; probar registro → reto → ejecución → duelo → resultado. Si el runner no está listo, publicar **solo** recorrido visual de lectura sin endpoint de ejecución.
4. Actualizar README con arquitectura real, pasos reproducibles, capturas anonimizadas, matriz de controles de ejecución y link de demo **después** de validarla. Configurar dominio/HTTPS/WSS y monitoreo básico solo con permiso de despliegue y rollback probado.

**Salida:** CI verde, smoke de 2 usuarios repetible, documentación reproducible y demo sin promesas de seguridad no verificadas.

### H4 — Segundo lenguaje y UI tipada, optativos (semanas 7–8+)

1. Evaluar primero una ampliación pequeña (por ejemplo JavaScript) con contrato `language` en request/modelo/runner y casos de prueba por lenguaje; si se necesita migración Flyway, escribirla como nueva versión y probar compatibilidad de submissions antiguas. Encapsular configuración de imágenes/límites por lenguaje, no permitir imágenes elegidas por el cliente.
2. Agregar tests de selección de lenguaje y aislamiento para cada runtime; solo tras pasar H2 y H3 considerar React/TS. La migración de frontend requiere decisión expresa sobre conservar módulos Vanilla, bundling de Monaco, rutas, estados WebSocket y CSS; documentar costo y beneficio antes de reescribir.

**Salida:** lenguaje adicional probado extremo a extremo **o** decisión documentada de diferirlo; una UI en React no sustituye evidencia de concurrencia/seguridad.

## Gates, exclusiones y seguimiento

| Gate | Comando / comprobación | Resultado esperado |
|---|---|---|
| Backend | `mvn test` en `backend/` | Código 0 y tests del área tocada en verde. |
| Empaquetado | `mvn package` en `backend/` | Código 0, JAR creado sin tests fallidos. |
| Sandbox | Test de integración Docker definido en H2 | Código 0; límites, timeout, cleanup y fallo cerrado comprobados. |
| Duelos | Smoke reproducible de dos usuarios en H3 | Secuencia de eventos y autorización esperadas; registrar entorno. |
| Revisión | `git status --short` y `git diff --check` en `code-duel/` | Solo archivos del hito, sin errores de whitespace. |

**No incluido en el primer release:** reescritura React/TS, C++, lenguaje arbitrario, ejecución sobre servidor público sin runner aislado. **Mantenimiento:** cada lenguaje futuro debe conservar límites y errores de H2; ante cualquier cambio del runner volver a ejecutar integración Docker y pruebas de flujo de duelo. Detener ejecución del plan si el código de referencia cambió sustancialmente desde `34a7546`.
