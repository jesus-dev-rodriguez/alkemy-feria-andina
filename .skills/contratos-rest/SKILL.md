---
name: disenar-contratos-rest
description: >-
  Diseña y documenta contratos de endpoints REST en docs/api-<domain>.md a
  partir de un modelo de datos aprobado en una cadena de prompts. Usar al
  definir método, ruta, body, respuestas exitosas y errores HTTP del MVP sin
  escribir ni revisar código.
compatibility: >-
  No requiere herramientas externas. Consultar docs/api-<domain>.md (sección
  Modelo), historias-usuario.md, README.md, agents.md y
  .skills/modelo-datos/SKILL.md.
---

# Contratos REST por Dominio (`docs/api-<domain>.md`)

Genera o actualiza documentación de contratos REST dentro de una **cadena de prompts**, consumiendo el modelo de datos ya aprobado para producir una tabla Markdown lista para integrar en `docs/api-<domain>.md`.

## 1. Entradas y Cadena de Prompts

1. **Modelo aprobado (eslabón previo)**: leer la sección `## Modelo` de `docs/api-<domain>.md` (o el modelo pegado en el prompt, producido con `.skills/modelo-datos/SKILL.md` / `.skills/backend-developer/SKILL.md`).
2. **Contexto del proyecto**: leer `historias-usuario.md` (`HU-1`–`HU-5`), `README.md` y `agents.md`.
3. **Preservación del documento**: si `docs/api-<domain>.md` existe, agregar o actualizar `## Contratos REST` debajo de `## Modelo` **sin alterar** el modelo aprobado. Si el usuario solo entrega un fragmento o pide la tabla en respuesta, devolverla lista para copiar.

## 2. Alcance y Restricciones

- **Solo documentación (sin código)**: prohibido escribir, modificar o revisar código fuente, tests o DDL SQL; tampoco rediseñar tablas aprobadas.
- **Estricto alcance del MVP**: prohibido incluir pagos en línea, envíos/logística con seguimiento, notificaciones automáticas o entidad `venta` (`README.md`).
- **Fidelidad al modelo**: usar nombres de dominios y campos en español (`cooperativas`, `usuarios`, `productos`, `pedidos`, `detalle_pedidos`), respetar el aislamiento por cooperativa y la secuencia `recibido` → `preparado` → `entregado`.
- **Separación de flujo**: no crear issues ni duplicar reglas de commits; para versionar usar `.skills/commits/SKILL.md`.

## 3. Convención de Rutas, Roles y Tabla Markdown

- **Rutas en castellano bajo `/api/...`** (en plural según dominio):
  - `producto` (`docs/api-productos.md`, `HU-2`): `/api/productos`, `/api/productos/:id` (`DELETE` como baja lógica `activo = false`).
  - `pedido` (`docs/api-pedidos.md`, `HU-3`–`HU-5`): `/api/pedidos`, `/api/pedidos/:id/estado`, `/api/pedidos/resumen-ventas` (`GET` por producto y mes sin tabla `ventas`).
  - `cooperativa` (`docs/api-cooperativas.md`) y acceso (`HU-1` en `docs/api-auth.md` o `docs/api-usuarios.md`: `POST /api/auth/login`).
- **Identidad y aislamiento**: asumir que `usuario_id`, `rol` (`cooperativa` | `comprador`) y `cooperativa_id` (cuando `rol === 'cooperativa'`) se obtienen de la sesión/token autenticado, no del body enviado por el cliente.
- **Formato obligatorio de tabla** (JSON compacto en una línea dentro de backticks; usar `—` si no hay body):

```markdown
| Método | Ruta | Rol | Body de ejemplo | Respuestas exitosas | Errores |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `POST` | `/api/pedidos` | `comprador` | `{"cooperativa_id":1,"items":[{"producto_id":3,"cantidad":2}]}` | `201 {"id":10,"estado":"recibido"}` | `400/401/403/404/409 {"error":"..."}` |
```

## 4. Guía de Códigos HTTP y Errores

Todos los errores `4xx` usan el contrato único `{ "error": string }`:

- `200` lectura, actualización, cambio de estado o baja lógica; `201` alta de recurso o creación de pedido.
- `400` payload inválido o campos obligatorios faltantes.
- `401` sin sesión activa o credenciales inválidas (`HU-1`).
- `403` rol no autorizado o intento de acceso a otra cooperativa.
- `404` recurso inexistente o fuera de la cooperativa visible.
- `409` conflicto de stock insuficiente al confirmar pedido (`HU-3`).
- `422` regla de negocio o transición inválida distinta de `recibido → preparado → entregado` (`HU-4`).

## 5. Autoverificación Obligatoria

Antes de cerrar la respuesta o guardar `docs/api-<domain>.md`, validar explícitamente las dos preguntas de evaluación del equipo:

1. **¿Cubre los casos del MVP?** Confirmar trazabilidad con cada `HU` del dominio y ausencia de endpoints o campos fuera del MVP.
2. **¿Los códigos HTTP tienen sentido?** Confirmar semántica de cada código de éxito/error y uso estricto de `{ "error": string }`.
