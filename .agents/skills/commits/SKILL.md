---
name: crear-commits
description: >-
  Crea commits atómicos siguiendo Conventional Commits en español (catálogo
  cerrado de tipos, scope obligatorio, matriz de mapeo tipo/scope, verbo en
  infinitivo, body explicativo y máximo 1 archivo por commit). Usar al preparar
  staging o ejecutar commits git; no usar para crear ramas, gestionar issues,
  ejecutar pruebas/lint ni editar código.
compatibility: >-
  Requiere git CLI con identidad configurada y rama de trabajo ya creada.
---

# Creación de Commits

Registra cambios en commits atómicos, no interactivos y con UTF-8 íntegro (tildes y `ñ`).

## 1. Formato Obligatorio

```text
<tipo>(<scope>): <verbo_infinitivo> <descripción>

<body explicativo: qué cambia y por qué>
```

- **Tipos permitidos**: `feat`, `fix`, `docs`, `test`, `refactor`, `chore`, `ci`.
- **Scopes permitidos** (obligatorio, en minúsculas; priorizar dominio si aplica):
  - *Dominios*: `producto`, `pedido`, `cooperativa`, `usuario`, `metricas`.
  - *Transversales/infra*: `ui`, `api`, `db`, `agents`, `ci`, `repo`.
- **Matriz de mapeo `tipo` + `scope`**:

| Naturaleza del cambio / rutas | `tipo` | `scope` | Regla clave |
| :--- | :--- | :--- | :--- |
| Skills, reglas o guías de agentes (`.agents/skills/**`, `agents.md`) | `chore` | `agents` | Todo cambio (alta, mejora o corrección) usa `chore(agents)`; no usar `docs`, `feat` ni `fix`. |
| Nueva funcionalidad de negocio o técnica | `feat` | dominio o `ui`/`api`/`db` | Priorizar scope de dominio si aplica. |
| Corrección de error en código o lógica | `fix` | dominio o `ui`/`api`/`db` | Solo defectos de código o comportamiento funcional. |
| Reestructuración sin cambio de comportamiento | `refactor` | dominio o `ui`/`api`/`db` | Mantiene comportamiento externo intacto. |
| Documentación funcional o técnica (`README.md`, `docs/**`, `historias-usuario.md`) | `docs` | dominio o `repo` | Excluye `.agents/skills/**` y `agents.md`. |
| Pruebas (`*.test.*`, `*.spec.*`, `tests/**`) | `test` | dominio o `ui`/`api`/`db` | Separar en commit posterior al código o fix. |
| Pipelines y workflows (`.github/workflows/**`) | `ci` | `ci` | Solo automatización de CI/CD. |
| Tooling, dependencias o mantenimiento general (`package.json`, `.gitignore`) | `chore` | `repo` | Tareas de repositorio fuera de `agents` y `ci`. |

- **Verbos en infinitivo** (lista cerrada): `crear`, `agregar`, `actualizar`, `corregir`, `refactorizar`, `eliminar`, `documentar`, `configurar`.
- **Cabecera**: `<= 50` caracteres ideal / `<= 72` máximo duro; español, minúsculas tras `:` (salvo siglas/nombres propios) y sin punto final.
- **Body** (obligatorio): línea en blanco tras la cabecera, líneas `<= 72` chars; explica **qué** cambia y **por qué** sin repetir el título. Footer opcional `Refs: #<N>` tras otra línea en blanco (evitar `Closes #N` en commits intermedios).

## 2. Atomicidad y Reglas Operativas

- **Máximo 1 archivo por commit**: `git diff --cached --name-only` debe devolver exactamente 1 ruta (nunca `.env` ni `.env.*` reales, salvo plantillas como `.env.example`).
- **Dividir archivos grandes o mixtos**: si un archivo mezcla responsabilidades o cambios extensos, particiónalo en múltiples commits usando [granularizacion.md](./references/granularizacion.md).
- **Cero comandos interactivos o ciegos**: prohibido `git add -p`, `git add -i`, `git add .`, `git add -A`, `git commit` sin `-F`/`-m`, `--amend` o `--no-verify` sin permiso explícito.
- **Guardarraíl de rama**: verifica `git branch --show-current`; si estás en `main`/`master`, detente y delega a `.agents/skills/issues/SKILL.md`.

## 3. Flujo de Ejecución

1. **Inspección**: revisa rama, working tree y staging (`git status --short`, `git diff --stat`, `git diff --cached --name-only`; si hay archivos pre-stageados, limpia con `git restore --staged .`).
2. **Planificación**: ordena una secuencia de `K` commits de 1 archivo (código/fix → tests → docs), aplicando [granularizacion.md](./references/granularizacion.md) cuando toque partir un archivo.
3. **Validación previa al commit** (antes de ejecutar `git commit`):
   - Verifica `tipo` y `scope` contra la matriz de mapeo (p. ej. `chore(agents)` para `.agents/skills/**` y `agents.md`).
   - Verifica que el verbo tras `:` esté en infinitivo dentro del catálogo permitido y sin punto final.
   - Verifica la longitud de la cabecera (`<= 50` ideal / `<= 72` máximo duro) y la presencia de `body` con líneas `<= 72` caracteres.
4. **Staging y commit UTF-8** (repetir por unidad):
   - Stagear 1 archivo (o hunk): `git add -- "<ruta>"` y confirmar `git diff --cached --name-only`.
   - **Bash**:
     ```bash
     git commit -F - <<'EOF'
     feat(producto): agregar validación de stock mínimo

     Impide registrar productos con stock negativo al persistir en SQL.
     EOF
     ```
   - **PowerShell**: seguir [commit-utf8-powershell.md](./references/commit-utf8-powershell.md).
5. **Verificación final**: `git diff --cached --name-only` vacío, `git log -n <K> --format=fuller` (tildes intactas) y `git status --short`.
