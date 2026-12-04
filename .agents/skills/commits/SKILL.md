---
name: crear-commits
description: >-
  Crea commits atómicos siguiendo Conventional Commits en español (catálogo
  cerrado de tipos, scope obligatorio, verbo en infinitivo, body explicativo y
  máximo 1 archivo por commit). Usar al preparar staging o ejecutar commits git;
  no usar para crear ramas, gestionar issues ni editar código.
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
  - *Transversales/infra*: `ui`, `api`, `db`, `skills`, `agents`, `ci`, `repo`.
- **Verbos en infinitivo** (lista cerrada): `crear`, `agregar`, `actualizar`, `corregir`, `refactorizar`, `eliminar`, `documentar`, `configurar`.
- **Cabecera**: `<= 50` caracteres ideal / `<= 72` máximo duro; español, minúsculas tras `:` (salvo siglas/nombres propios) y sin punto final.
- **Body** (obligatorio): línea en blanco tras la cabecera, líneas `<= 72` chars; explica **qué** cambia y **por qué** sin repetir el título. Footer opcional `Refs: #<N>` tras otra línea en blanco (evitar `Closes #N` en commits intermedios).

## 2. Atomicidad y Reglas Operativas

- **Máximo 1 archivo por commit**: `git diff --cached --name-only` debe devolver exactamente 1 ruta (nunca `.env` ni `.env.*` reales, salvo plantillas como `.env.example`).
- **Dividir archivos grandes o mixtos**: si un archivo mezcla responsabilidades o cambios extensos, particiónalo en múltiples commits usando [granularizacion.md](./references/granularizacion.md).
- **Cero comandos interactivos o ciegos**: prohibido `git add -p`, `git add -i`, `git add .`, `git add -A`, `git commit` sin `-F`/`-m`, `--amend` o `--no-verify` sin permiso explícito.
- **Guardarraíl de rama**: verifica `git branch --show-current`; si estás en `main`/`master`, detente y delega a `.agents/skills/issues/SKILL.md`.

## 3. Flujo de Ejecución

1. **Inspección**: revisa rama, working tree (`git status --short`, `git diff --stat`, `git diff --cached --name-only`; si hay archivos pre-stageados, limpia con `git restore --staged .`) y no ejecutes `npm test`/`npm run lint` salvo que falte verificar cambios y exista `package.json` con esos scripts.
2. **Planificación**: ordena una secuencia de `K` commits de 1 archivo (código/fix → tests → docs), aplicando [granularizacion.md](./references/granularizacion.md) cuando toque partir un archivo.
3. **Staging y commit UTF-8** (repetir por unidad):
   - Stagear 1 archivo (o hunk): `git add -- "<ruta>"` y confirmar `git diff --cached --name-only`.
   - **Bash**:
     ```bash
     git commit -F - <<'EOF'
     feat(producto): agregar validación de stock mínimo

     Impide registrar productos con stock negativo al persistir en SQL.
     EOF
     ```
   - **PowerShell** (evita corrupción de tildes en pipes): `$f = [IO.Path]::GetTempFileName(); [IO.File]::WriteAllText($f, $msg, [Text.UTF8Encoding]::new($false)); try { git commit -F $f } finally { Remove-Item $f -ErrorAction SilentlyContinue }`.
4. **Verificación final**: `git diff --cached --name-only` vacío, `git log -n <K> --format=fuller` (tildes intactas) y `git status --short`.
