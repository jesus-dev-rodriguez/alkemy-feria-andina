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

- **Sin prompts interactivos y codificación UTF-8**: pasa siempre `--title` y `--body-file`.
  - **Riesgo en Windows PowerShell**: enviar texto por tubería con `--body-file -` usa `$OutputEncoding`, que por defecto puede no ser UTF-8 y reemplazar caracteres acentuados (`á, é, í, ó, ú, ñ`) por `?` antes de que `gh` reciba el cuerpo. La sintaxis heredoc `<<'EOF'` solo aplica a `bash`.
  - **Método recomendado (archivo UTF-8 sin BOM)**: guarda el cuerpo en un archivo UTF-8 sin BOM (en PowerShell usa `[System.IO.File]::WriteAllText($ruta, $cuerpo, [System.Text.UTF8Encoding]::new($false))`, ya que `Out-File -Encoding utf8` en PowerShell 5.1 agrega BOM), pásalo con `--body-file <ruta>` y elimina el archivo temporal al terminar.
  - **Alternativa por entrada estándar (`--body-file -`)**: en `bash` usa `--body-file - <<'EOF'` con locale UTF-8; en PowerShell configura antes codificación UTF-8 explícita:
    ```powershell
    $utf8 = [System.Text.UTF8Encoding]::new($false)
    $OutputEncoding = $utf8
    [Console]::InputEncoding = $utf8
    [Console]::OutputEncoding = $utf8
    ```
- **Salida JSON y verificación de tildes**: usa `--json <campos>` y `-q/--jq` en lugar de texto tabular. Tras crear, editar o comentar con texto acentuado, consulta `gh issue view <N> --json body` (con `[Console]::OutputEncoding = [System.Text.Encoding]::UTF8` en PowerShell) y comprueba que las tildes se conservaron sin signos `?` antes de dar la operación por terminada.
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
  Método seguro con archivo UTF-8 sin BOM (recomendado en Windows PowerShell; usa `'@` literal para que los backticks de Markdown no se interpreten como escapes):
  ```powershell
  $cuerpo = @'
  ## Descripción

  Validación de tildes: acción, código, número y vínculo en operación.
  '@
  [System.IO.File]::WriteAllText("issue-body.md", $cuerpo, [System.Text.UTF8Encoding]::new($false))
  gh issue create --title "<TÍTULO>" --label "<LABEL>" --body-file "issue-body.md"
  Remove-Item "issue-body.md"
  ```
  En `bash` (con locale UTF-8) también puedes usar `--body-file - <<'EOF'`. Admite `--parent <N>`, `--blocked-by <N>`, `--blocking <N>`, `--assignee "@me"`. Verifica luego con `gh issue view <N> --json number,title,body,url` que las tildes se conservaron.
- **Editar o sobrescribir**:
  ```bash
  gh issue edit <N> --add-label "<L>" --remove-label "<L>" --parent <PADRE>
  gh issue edit <N> --title "<TÍTULO>" --body-file "issue-body.md"
  ```
  (En `bash` puedes usar `--body-file - <<'EOF'`). Verifica después con `gh issue view <N> --json title,body`.
- **Comentar, cerrar y reabrir**:
  `gh issue comment <N> --body-file "comment.md"` (archivo UTF-8 sin BOM, o `--body-file - <<'EOF'` en `bash`), `gh issue close <N> --reason "completed|not planned" --comment "..."`, `gh issue reopen <N> --comment "..."`. Verifica los comentarios acentuados con `gh issue view <N> --json comments`.

## 4. Referencias Bajo Demanda

Consulta estos archivos solo cuando necesites flags avanzados o filtros `jq`:

- Flags completos (`edit`, `search`, dependencias, API auxiliar): [gh-cli-reference.md](./references/gh-cli-reference.md)
- Recetas `jq` listas para copiar: [jq-recipes.md](./references/jq-recipes.md)
