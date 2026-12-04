---
name: contratos-rest
description: >-
  Documenta contratos de endpoints REST en docs/api-<domain>.md a partir de un
  modelo de datos aprobado dentro de una cadena de prompts. Usar para definir
  método, ruta, body de ejemplo, respuestas exitosas y errores HTTP del MVP de
  cualquier dominio sin escribir ni revisar código.
compatibility: >-
  No requiere herramientas externas. Consultar docs/api-<domain>.md (modelo
  aprobado), historias-usuario.md, README.md y agents.md.
---

# Contratos REST por Dominio (`docs/api-<domain>.md`)

Estandariza la etapa de documentación de contratos REST en una **cadena de prompts**: convierte el modelo de datos aprobado de **cualquier dominio** en una tabla Markdown lista para integrar en `docs/api-<domain>.md`.

## 1. Entradas de la Cadena de Prompts

1. **Modelo aprobado (eslabón previo):** leer la sección del modelo en `docs/api-<domain>.md` (o el modelo entregado en el prompt).
2. **Alcance y convenciones del proyecto:** consultar `historias-usuario.md`, `README.md` y `agents.md` para alinear el contrato al MVP y a las convenciones del repositorio.

## 2. Alcance y Restricciones

- **Solo documentación (sin código):** prohibido escribir, modificar o revisar código fuente, tests o DDL SQL; tampoco alterar ni rediseñar el modelo aprobado.
- **Agnóstica de dominio:** aplicar el mismo estándar a cualquier `<domain>` del proyecto sin asumir reglas propias de un único módulo.
- **Estricto alcance del MVP:** incluir únicamente endpoints y campos necesarios para cubrir las historias del dominio dentro del MVP; excluir toda capacidad fuera del alcance declarado en `README.md` o en el prompt.
- **Idioma y fidelidad al modelo:** usar rutas en castellano y plural (`/api/<recurso>`), conservando los nombres de campos y restricciones del modelo aprobado.
- **Sin solapamiento:** no duplicar reglas de commits ni de issues; cuando corresponda versionar, delegar en `.agents/skills/commits/SKILL.md`.

## 3. Flujo de Trabajo

1. **Delimitar el dominio:** identificar las entidades del modelo aprobado y las historias de usuario (`HU`) aplicables al `<domain>` solicitado.
2. **Definir endpoints mínimos:** listar solo las operaciones necesarias para esas `HU`, evitando endpoints especulativos o de futuras fases.
3. **Redactar la tabla Markdown:** entregar una única tabla con JSON compacto en una línea (usar `—` si no aplica body):

```markdown
| Método | Ruta | Body de ejemplo | Respuestas exitosas | Errores |
| :--- | :--- | :--- | :--- | :--- |
| `<MÉTODO>` | `/api/<recurso>` | `{"campo":"valor"}` | `201 {"id":1,"campo":"valor"}` | `400/401/403/404/409 {"error":"..."}` |
```

4. **Integrar en la documentación:** si existe `docs/api-<domain>.md`, agregar o actualizar la sección `## Contratos REST` debajo del modelo **sin modificar** la sección aprobada. Si el prompt pide solo la tabla o no indica archivo destino, devolver la tabla lista para copiar.

## 4. Guía Semántica de Códigos HTTP

Todos los errores deben respetar el formato `{ "error": string }`:

- `200`: lectura, actualización o baja exitosa; `201`: creación exitosa de un recurso.
- `400` / `422`: payload inválido, campos obligatorios faltantes o regla de negocio incumplida.
- `401` / `403`: autenticación ausente/inválida o permisos insuficientes.
- `404`: recurso inexistente o inaccesible.
- `409`: conflicto con el estado actual o unicidad del recurso.

## 5. Autoverificación Obligatoria

Antes de cerrar la respuesta o guardar `docs/api-<domain>.md`, comprobar explícitamente las dos preguntas de control del equipo:

1. **¿Cubre los casos del MVP?** Confirmar trazabilidad con cada `HU` del dominio y ausencia de endpoints o campos fuera de alcance.
2. **¿Los códigos HTTP tienen sentido?** Confirmar la coherencia semántica de cada código de éxito/error y el uso estricto de `{ "error": string }`.
