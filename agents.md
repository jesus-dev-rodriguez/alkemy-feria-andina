# Instrucciones para agentes

Estas pautas aplican a cualquier agente que trabaje en este repositorio.

## Stack tecnológico

- Frontend: React, TypeScript y Redux Toolkit.
- Backend: Node.js y Express.
- Base de datos: SQL; todas las consultas deben usar parámetros.
- Pruebas: Vitest, Testing Library y Supertest.
- Integración continua: GitHub Actions.

## Comandos

El repositorio todavía no tiene `package.json` ni scripts npm configurados. Cuando estén disponibles, se prevén estos comandos:

- Instalar dependencias: `npm install`.
- Ejecutar pruebas: `npm test`.
- Revisar estilo: `npm run lint`.

No des por hecho que estos comandos funcionan hasta que los scripts correspondientes estén definidos en el proyecto.

## Convenciones

- Usar TypeScript en modo estricto y no utilizar `any`.
- Nombrar los dominios en castellano: `producto`, `pedido` y `cooperativa`.
- Usar Conventional Commits en español siguiendo `.agents/skills/commits/SKILL.md`, con formato `<tipo>(<scope>): <verbo_infinitivo> <descripción>`, `body` explicativo y prefijos `feat`, `fix`, `docs`, `test`, `refactor`, `chore` o `ci`.
- Antes de modificar archivos para una issue, crear y verificar la rama vinculada siguiendo `.agents/skills/issues/SKILL.md`; crear una rama con `git` no garantiza que GitHub la asocie.

## Restricciones

- No agregar dependencias sin avisar previamente.
- No leer ni modificar archivos `.env`.
- No cambiar la estructura de carpetas del proyecto.
