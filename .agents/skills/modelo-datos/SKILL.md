---
name: disenar-modelo-datos
description: >-
  Diseña y valida el modelo de datos relacional SQL de Feria Andina en español
  (tablas cooperativas, productos y pedidos) a partir de historias de usuario y
  RF, sin entidad venta ni relaciones N:N. Usar al modelar o revisar esquemas SQL.
compatibility: >-
  No requiere herramientas externas. Consultar historias-usuario.md,
  .agents/skills/historias-usuario/SKILL.md, README.md y agents.md.
---

# Diseño del Modelo de Datos

Define esquemas SQL mínimos, normalizados y trazables a las historias de usuario (`HU`) y requerimientos funcionales (`RF`).

## 1. Fuentes y Trazabilidad

- **Entradas obligatorias**: leer `historias-usuario.md` (o las `HU` generadas con `.agents/skills/historias-usuario/SKILL.md`), los `RF` vigentes, `README.md` y `agents.md`.
- **Atributos necesarios y suficientes**: cada tabla y columna debe responder a una `HU`/`RF` concreta. Prohibido agregar campos fuera del MVP (pagos en línea, envíos, notificaciones).
- **No crear issues**: prohibido crear nuevas issues o sub-issues sin consultar antes al usuario.

## 2. Tablas, Relaciones y Restricciones Estructurales

- **Tablas núcleo obligatorias**: `cooperativas`, `productos` y `pedidos` (nombres en castellano y `snake_case`, con PK `id` y FKs explícitas).
- **Roles y acceso (`RF1`)**: diferenciar `cooperativa` y `comprador` con login simple (p. ej. tabla `usuarios` con `rol` y `cooperativa_id` nullable en relación `1:N` con `cooperativas`).
- **Prohibido relaciones `N:N`**: toda relación entre tablas debe ser `1:N`. Nunca dejar relaciones muchos-a-muchos directas (p. ej. `productos <-> pedidos` o `cooperativas <-> compradores`). Si un pedido incluye múltiples productos (`RF3`, `RF5`), descomponer con tabla intermedia explícita (`detalle_pedidos`: `1:N` desde `pedidos` y `1:N` desde `productos`).
- **Prohibido entidad `venta`**: nunca crear tabla/entidad `ventas`. El panel de ventas por producto y mes (`RF5`) se obtiene consultando `pedidos` (estado y fecha) junto con sus ítems/productos.

## 3. Atributos Base por Tabla (compatibles con `HU-1`–`HU-5`)

- `cooperativas`: `id`, `nombre`.
- `usuarios` (`RF1`): `id`, `email`/`identificador` único, `password_hash`, `rol` (`'cooperativa' | 'comprador'`), `cooperativa_id` (FK `1:N`, nullable para `comprador`).
- `productos` (`RF2`): `id`, `cooperativa_id` (FK `1:N`), `nombre`, `precio`, `stock` (`CHECK (stock >= 0)`), `activo` (baja lógica).
- `pedidos` (`RF3`, `RF4`, `RF5`): `id`, `cooperativa_id` (FK `1:N`), `comprador_id` (FK `1:N` a `usuarios`), `estado` (`'recibido' | 'preparado' | 'entregado'`), `created_at` (fecha para agrupar por mes).
- `detalle_pedidos` (`RF3`, `RF5`, resuelve `1:N` sin `N:N`): `id`, `pedido_id` (FK `1:N`), `producto_id` (FK `1:N`), `cantidad` (`CHECK (cantidad > 0)`), `precio_unitario`.

## 4. Verificación del Modelo

1. Confirmar compatibilidad 1 a 1 con cada `RF`/`HU` y que todas las consultas previstas puedan parametrizarse en SQL (`agents.md`).
2. Comprobar que no existan relaciones `N:N`, ni tabla `ventas`, ni atributos sin uso en las `HU`.
3. Entregar diagrama/tablas en formato legible; para versionar cambios seguir `.agents/skills/commits/SKILL.md`.
