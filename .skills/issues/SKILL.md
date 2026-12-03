---
name: consumir-issues
description: >-
  Marco operativo para usar GitHub CLI (gh) con issues: consulta rápida por tema
  (incluye sub-issues), lectura de contexto, creación, edición/sobrescritura,
  comentarios, ramas y cierre. Usar al buscar issues existentes o cuando otra
  skill delegue operaciones sobre GitHub Issues.
compatibility: >-
  Requiere gh CLI autenticado con acceso al repositorio (scope repo).
---

# Marco de GitHub Issues (`gh` CLI)

Provee la interfaz operativa sobre `gh` para gestionar issues. **No define
plantillas de contenido**: el título y el cuerpo provienen de la skill
especializada llamante o del usuario.

## 1. Preflight

```bash
bash .skills/consumir-issues/scripts/check_gh_env.sh
```

Para otro repositorio, pasa `OWNER/REPO` al script o `-R OWNER/REPO` a `gh`. Si
`gh` falta o no está autenticado, detente e informa el error.

## 2. Reglas de Operación

- **Sin prompts interactivos**: pasa siempre `--title` / `--body-file - <<'EOF'` (con comillas simples en `'EOF'`).
- **Salida JSON**: usa `--json <campos>` y `-q/--jq` en lugar de texto tabular.
- **Protección al sobrescribir**: `gh issue edit --body/--body-file` reemplaza todo el cuerpo; lee antes con `gh issue view <N> --json title,body` salvo reemplazo total.
- **Validar antes de mutar**: comprueba duplicados con búsqueda previa y etiquetas válidas con `gh label list`.
- **No destructividad**: no uses `gh issue delete` sin confirmación explícita; usa `gh issue close`.

## 3. Operaciones Base

- **Consulta rápida por tema (issues y sub-issues)**:
  ```bash
  gh issue list --state all --search "<TEMA>" --limit 20 \
    --json number,title,body,state,labels,parent,subIssuesSummary,url
  ```
  Si `parent != null`, reporta que es sub-issue de `#<parent.number>`; si `subIssuesSummary.total > 0`, amplía con `gh issue view <N> --json subIssues,comments`.
- **Consumir issue para trabajo**:
  ```bash
  gh issue view <N> --json number,title,body,state,labels,assignees,parent,subIssues,blockedBy,blocking,comments,url
  gh issue develop --list <N>
  ```
  Verifica bloqueadores abiertos en `blockedBy.nodes` y revisa `CONTRIBUTING.md` antes de crear ramas.
- **Crear issue / sub-issue**:
  ```bash
  gh issue create --title "<TITULO>" --label "<LABEL>" --body-file - <<'EOF'
  <CUERPO>
  EOF
  ```
  Admite `--parent <N>`, `--blocked-by <N>`, `--blocking <N>`, `--assignee "@me"`. Verifica luego con `gh issue view <N> --json number,title,url`.
- **Editar o sobrescribir**:
  ```bash
  gh issue edit <N> --add-label "<L>" --remove-label "<L>" --parent <PADRE>
  gh issue edit <N> --title "<TITULO>" --body-file - <<'EOF'
  <CUERPO_COMPLETO>
  EOF
  ```
- **Comentar, cerrar y reabrir**:
  `gh issue comment <N> --body-file - <<'EOF'`, `gh issue close <N> --reason "completed|not planned" --comment "..."`, `gh issue reopen <N> --comment "..."`.

## 4. Referencias Bajo Demanda

Consulta estos archivos solo cuando necesites flags avanzados o filtros `jq`:

- Flags completos (`edit`, `search`, dependencias, API auxiliar): [gh-cli-reference.md](./references/gh-cli-reference.md)
- Recetas `jq` listas para copiar: [jq-recipes.md](./references/jq-recipes.md)
