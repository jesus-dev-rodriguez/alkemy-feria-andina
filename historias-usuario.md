# Historias de Usuario — Feria Andina (MVP)

Transformación de los requerimientos funcionales `RF1` a `RF5` aplicando `.agents/skills/historias-usuario/SKILL.md`.

### HU-1: Login simple para cooperativa y comprador (Estimación: S)
**Requisito origen:** RF1

Como cooperativa o comprador, quiero iniciar sesión de forma simple según mi rol, para acceder a las operaciones correspondientes a mi perfil.

**Criterios de aceptación:**
- [ ] El inicio de sesión simple permite autenticarse distinguiendo los roles `cooperativa` y `comprador`.
- [ ] Al autenticarse con credenciales válidas, el usuario ingresa con el rol asignado (`cooperativa` o `comprador`).
- [ ] Ante credenciales inválidas, el sistema rechaza el acceso e informa el error sin iniciar sesión.

### HU-2: ABM de productos con control de stock (Estimación: M)
**Requisito origen:** RF2

Como cooperativa, quiero dar de alta, modificar y dar de baja productos junto con su stock, para mantener actualizado el catálogo disponible.

**Criterios de aceptación:**
- [ ] La cooperativa puede crear un producto registrando sus datos y su cantidad de stock inicial.
- [ ] La cooperativa puede modificar la información y el stock de un producto existente.
- [ ] La cooperativa puede dar de baja un producto para que deje de estar disponible.

### HU-3: Armado y confirmación de pedido según stock (Estimación: M)
**Requisito origen:** RF3

Como comprador, quiero armar un pedido y confirmarlo validando que no supere el stock, para asegurar que la solicitud respete la disponibilidad real.

**Criterios de aceptación:**
- [ ] El comprador puede seleccionar productos y cantidades para armar un pedido antes de confirmarlo.
- [ ] Al confirmar, el sistema verifica que ninguna cantidad solicitada supere el stock disponible del producto.
- [ ] Si una cantidad excede el stock disponible, el sistema impide confirmar el pedido e informa el problema.

### HU-4: Cambio de estado del pedido por cooperativa (Estimación: M)
**Requisito origen:** RF4

Como cooperativa, quiero actualizar el estado de cada pedido en la secuencia recibido, preparado y entregado, para llevar el seguimiento de entrega.

**Criterios de aceptación:**
- [ ] La cooperativa visualiza los pedidos con su estado actual.
- [ ] La cooperativa puede cambiar el estado del pedido siguiendo el flujo `recibido` → `preparado` → `entregado`.
- [ ] El nuevo estado queda guardado y visible tras la actualización.

### HU-5: Panel de ventas por producto y por mes (Estimación: L)
**Requisito origen:** RF5 (Nuevo en este módulo)

Como cooperativa, quiero visualizar un panel con las ventas agrupadas por producto y por mes, para consultar el volumen vendido en cada período.

**Criterios de aceptación:**
- [ ] El panel muestra las ventas organizadas por producto y por mes.
- [ ] Los valores mostrados reflejan correctamente los pedidos registrados en cada mes y producto.
- [ ] Si un período no tiene ventas registradas, el panel muestra un estado vacío sin fallos.
