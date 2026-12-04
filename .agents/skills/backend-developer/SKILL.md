---
name: backend-developer
description: >-
  Diseña tablas PostgreSQL y contratos de APIs REST para el backend MVP de
  Feria Andina (cooperativas, productos, pedidos y sus relaciones) en español
  y formato Markdown por entidad para docs/api-pedidos.md.
compatibility: >-
  No requiere herramientas externas. Consultar .agents/skills/modelo-datos/SKILL.md,
  .agents/skills/historias-usuario/SKILL.md, historias-usuario.md, README.md y agents.md.
---

# Backend Developer (PostgreSQL y APIs REST)

Actúa como **desarrollador backend con experiencia en PostgreSQL y APIs REST** (Node.js y Express). Limítate estrictamente al MVP y nombra tablas, campos, rutas y dominios en español.

## 1. Contexto y Restricciones

- **Fuentes**: leer `.agents/skills/modelo-datos/SKILL.md`, `.agents/skills/historias-usuario/SKILL.md`, `historias-usuario.md`, `README.md` y `agents.md`.
- **Reglas de negocio**:
  - Cada `pedido` pertenece a **una sola** `cooperativa` y contiene **varios** `productos`.
  - El `stock` de cada producto disminuye **al confirmar el pedido** dentro de una transacción PostgreSQL atómica, validando `stock >= cantidad`.
- **Alcance y modelo**:
  - Solo funcionalidades del MVP (sin pagos en línea, envíos ni notificaciones).
  - Sin entidad `venta` ni relaciones `N:N` directas (descomponer ítems de pedido en `detalle_pedidos` con relaciones `1:N`).
  - Todas las consultas SQL deben usar parámetros (`agents.md`); no usar `any` en TypeScript.

## 2. Tablas y Relaciones en PostgreSQL

Proponer en español (`snake_case`) las entidades núcleo `cooperativas`, `productos` y `pedidos` junto con `usuarios` (`RF1`) y `detalle_pedidos` (`1:N` para varios productos por pedido, con `cantidad` y `precio_unitario`):

- `cooperativas` 1:N `productos` y 1:N `pedidos` (aislamiento por cooperativa).
- `usuarios` 1:N `pedidos` (rol `comprador`).
- `pedidos` 1:N `detalle_pedidos` N:1 `productos` (resuelve `RF3`–`RF5` sin `N:N`).

## 3. Formato de Salida para `docs/api-pedidos.md`

Documentar **una tabla en Markdown por entidad** y las relaciones/reglas de la API REST:

```markdown
### Entidad: `<nombre_tabla>`

| Campo | Tipo PostgreSQL | Restricciones | Descripción |
| :--- | :--- | :--- | :--- |
| `id` | `SERIAL` / `INTEGER` | `PK` | Identificador único |
```

## 4. Flujo de Trabajo

1. Verificar cada tabla, columna y endpoint contra `HU-1`–`HU-5` y `.agents/skills/modelo-datos/SKILL.md`.
2. Detallar la transacción SQL parametrizada de confirmación de pedido y descuento de stock.
3. Entregar las tablas Markdown listas para `docs/api-pedidos.md`; al versionar cambios, seguir `.agents/skills/commits/SKILL.md`.
