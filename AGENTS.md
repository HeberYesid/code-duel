# Guía para agentes

## Estado y seguridad

Code Duel es una plataforma Spring Boot + frontend Vanilla JS. El ejecutor actual llama Python directamente en el host; no expongas la ruta de submissions ni afirmes aislamiento Docker hasta completar `plans/001-ejecucion-segura-y-demo.md` H2.

## Antes de cambiar

1. Lee `README.md`, `docs/arquitectura.md`, `docs/docker_code_execution.md` y el plan P0.
2. Revisa `git status --short`; conserva cambios ajenos.
3. Mantén el contrato de `TestResultResponse` y la cadena `SubmissionController → SubmissionService → CodeExecutionService`.
4. No añadas lenguajes ni publiques una demo antes de caracterizar y aislar el runner.

## Estructura

- `backend/`: Spring Boot, API, seguridad, persistencia y ejecución.
- `frontend/`: HTML, CSS y JavaScript modular.
- `docs/`: arquitectura, API y límites operativos.
- `plans/`: planes aprobados y gates.

## Verificación

```powershell
Set-Location backend
mvn test
mvn package
Set-Location ..
git diff --check
```

Los tests Docker del sandbox son obligatorios antes de habilitar submissions públicas. Si el sandbox no está disponible, falla cerrado; nunca uses ejecución local como fallback silencioso.
