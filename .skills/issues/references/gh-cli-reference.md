# Referencia Rápida de `gh issue` y `gh search issues`

Documentación de consulta bajo demanda para operaciones con GitHub Issues
mediante `gh` CLI. Todos los subcomandos aceptan `-R, --repo [HOST/]OWNER/REPO`
para operar fuera del repositorio actual.

---

## 1. Campos JSON disponibles

### En `gh issue list`, `gh issue view` y `gh issue status`

```text
assignees, author, blockedBy, blocking, body, closed, closedAt,
closedByPullRequestsReferences, comments, createdAt, id, isPinned, issueType,
labels, milestone, number, parent, projectCards, projectItems, reactionGroups,
state, stateReason, subIssues, subIssuesSummary, title, updatedAt, url
```

**Estructura de campos de jerarquía y dependencias:**

- `parent`: `null` o `{ id, number, state, title, url }`.
- `subIssues`: `{ nodes: [ { id, number, state, title, url } ], totalCount }`.
- `subIssuesSummary`: `{ completed, percentCompleted, total }`.
- `blockedBy` / `blocking`: `{ nodes: [...], totalCount }`.

### En `gh search issues`

```text
assignees, author, authorAssociation, body, closedAt, commentsCount, createdAt,
id, isLocked, isPullRequest, labels, number, repository, state, title,
updatedAt, url
```

> **Diferencia clave:** `gh issue list --search` permite incluir `parent` y
> `subIssuesSummary` directamente en `--json`, lo que facilita identificar si un
> resultado es una sub-issue. `gh search issues` permite búsqueda multi-repo y
> `--search-type hybrid|semantic`.

---

## 2. Buscar y Consultar por Tema

| Objetivo | Comando |
| :--- | :--- |
| Buscar por tema (incluye sub-issues y `parent`) | `gh issue list --state all --search "tema" --limit 20 --json number,title,body,state,parent,subIssuesSummary,url` |
| Listar abiertos (límite 30 por defecto) | `gh issue list --state open --limit 50 --json number,title,labels,assignees,url` |
| Filtrar por label (AND lógico) | `gh issue list --label "bug" --label "help wanted" --json number,title,url` |
| Filtrar por asignado o autor | `gh issue list --assignee "@me" --json number,title,state,url` |
| Ver relevancia del usuario | `gh issue status --json number,title,state,url` |
| Búsqueda lexical en el repo | `gh search issues "palabra clave" --repo OWNER/REPO --state open --json number,title,body,url` |
| Búsqueda sin un label específico | `gh search issues -- -label:duplicate --repo OWNER/REPO --state open --json number,title` |
| Búsqueda semántica/híbrida (GitHub.com) | `gh search issues "consulta" --search-type hybrid --repo OWNER/REPO --json number,title,body,url` |

> En `gh search issues`, los operadores booleanos `OR`/`AND` y los paréntesis
> deben pasarse como argumentos separados, no dentro de una sola cadena
> entrecomillada.

---

## 3. Leer / Consumir un Issue

```bash
# Contexto completo en JSON
gh issue view 123 --json \
  number,title,body,state,stateReason,labels,assignees,milestone,parent,subIssues,subIssuesSummary,blockedBy,blocking,comments,url

# Ver ramas vinculadas al issue (y verificar tras crear)
gh issue develop --list 123

# Crear rama vinculada desde base específica y hacer checkout
gh issue develop 123 --base main --name "123-mi-rama" --checkout
```

> **Ramas ya existentes:** `gh issue develop` crea una rama nueva vinculada en
> GitHub; no enlaza por sí solo una rama remota creada previamente con `git`.
> Si la rama ya existe, enlázala manualmente desde la sección *Development* del
> issue en GitHub. Si el usuario autoriza explícitamente recrear la referencia
> remota, preserva primero el commit antes de reemplazar nada:
>
> ```bash
> # 1. Respaldar el commit actual localmente antes de cualquier cambio remoto
> git branch backup/issue-123 HEAD
> git rev-parse HEAD
>
> # 2. Solo tras autorización explícita del usuario: eliminar remoto previo,
> #    recrear la rama vinculada, restaurar el commit preservado y subir
> git push origin --delete "<rama-previa>"
> gh issue develop 123 --base main --name "<nombre-rama>" --checkout
> git cherry-pick <SHA_INICIAL>..backup/issue-123   # o <SHA> si es un solo commit
> git push -u origin "<nombre-rama>"
> gh issue develop --list 123
> ```

---

## 4. Crear Issues (`gh issue create`)

Flags principales para ejecución no interactiva:

- `-t, --title <string>`: título del issue (obligatorio para evitar prompt).
- `-b, --body <string>` / `-F, --body-file <file>`: cuerpo (en Windows PowerShell usa un archivo UTF-8 sin BOM con `--body-file <ruta>`; en `bash` puedes usar `-F - <<'EOF'`).
- `-l, --label <name>`: agregar labels existentes (repetible o separadas por coma).
- `-a, --assignee <login>`: asignar usuarios (`"@me"`, `"@copilot"` o username).
- `-m, --milestone <name>`: asociar milestone por nombre.
- `-p, --project <title>`: añadir a GitHub Project (requiere scope `project`).
- `-T, --template <name>`: usar plantilla nativa del repo (`.github/ISSUE_TEMPLATE`) si existe.
- `--type <name>`: definir tipo de issue (si la organización/repo los habilitó).
- `--parent <num|url>`: crear como sub-issue del padre indicado.
- `--blocked-by <nums>` / `--blocking <nums>`: definir dependencias entre issues.
- `--attach <file#alt>`: adjuntar imagen/video (máx. 50 archivos por comando).

---

## 5. Editar y Sobrescribir (`gh issue edit`)

`gh issue edit {<numbers> | <urls>} [flags]` permite modificar metadatos o
sobrescribir título y cuerpo.

### Sobrescribir contenido (título / cuerpo)

> `--body` y `--body-file` **reemplazan por completo** el cuerpo existente.

```bash
# Sobrescribir solo el título
gh issue edit 123 --title "Nuevo título"

# Sobrescribir cuerpo desde archivo UTF-8 sin BOM (recomendado en PowerShell)
gh issue edit 123 --title "Nuevo título" --body-file "./issue-body.md"

# Alternativa en bash con heredoc
gh issue edit 123 --title "Nuevo título" --body-file - <<'EOF'
Nuevo contenido completo del issue.
EOF

# Adjuntar imagen/video manteniendo el cuerpo actual (se añade al final)
gh issue edit 123 --attach './captura.png#Estado actual'
```

### Editar metadatos, jerarquía y dependencias

```bash
# Labels, asignados, milestone, tipo y proyectos
gh issue edit 123 --add-label "bug,help wanted" --remove-label "question"
gh issue edit 123 --add-assignee "@me" --remove-assignee "usuario"
gh issue edit 123 --milestone "Version 1"   # o --remove-milestone
gh issue edit 123 --type "Bug"            # o --remove-type
gh issue edit 123 --add-project "Roadmap" --remove-project "v1"

# Jerarquía padre / sub-issues
gh issue edit 123 --parent 100            # o --remove-parent
gh issue edit 100 --add-sub-issue 123,124 --remove-sub-issue 125

# Dependencias (bloqueado por / bloqueando a)
gh issue edit 123 --add-blocked-by 200 --remove-blocked-by 199
gh issue edit 123 --add-blocking 300 --remove-blocking 301

# Edición por lote sobre múltiples issues (solo metadatos)
gh issue edit 23 34 --add-label "help wanted"
```

---

## 6. Comentar, Cerrar y Reabrir

```bash
# Agregar o editar último comentario propio (archivo UTF-8 sin BOM en PowerShell)
gh issue comment 123 --body-file "./comment.md"

# Alternativa en bash con heredoc
gh issue comment 123 --body-file - <<'EOF'
Actualización del estado.
EOF
gh issue comment 123 --edit-last --create-if-none --body "Texto actualizado"

# Cerrar con motivo explícito
gh issue close 123 --reason "completed" --comment "Implementado y verificado."
gh issue close 123 --reason "not planned" --comment "Descartado por cambio de alcance."
gh issue close 123 --duplicate-of 45

# Reabrir
gh issue reopen 123 --comment "Se requiere revalidación."
```

---

## 7. Consultar Metadatos Auxiliares del Repositorio

Antes de crear o editar issues con labels, milestones o plantillas nativas:

```bash
# Labels disponibles
gh label list --json name,description

# Milestones abiertos (REST API)
gh api repos/{owner}/{repo}/milestones --jq '.[] | {number, title, state}'

# Plantillas de issues en el repo (si existen en .github/ISSUE_TEMPLATE)
gh api repos/{owner}/{repo}/contents/.github/ISSUE_TEMPLATE --jq '.[].name' 2>/dev/null || true
```
