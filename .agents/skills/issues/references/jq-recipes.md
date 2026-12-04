# Recetas `jq` para Consumo por Agentes

Consultas listas para usar con `--json` y `-q/--jq` (el parser `jq` integrado
en `gh` CLI). Todas están diseñadas para minimizar ruido y devolver datos
accionables.

---

## 1. Consulta rápida por tema (incluye sub-issues y su contenido)

Busca issues abiertos o cerrados que coincidan con un tema en título, cuerpo o
comentarios, indicando si pertenecen a un issue padre y devolviendo su contenido:

```bash
gh issue list --state all --search "<TEMA>" --limit 20 \
  --json number,title,body,state,labels,parent,subIssuesSummary,url \
  -q '[.[] | {
    number,
    title,
    state,
    isSubIssue: (.parent != null),
    parent: (if .parent then {number: .parent.number, title: .parent.title, state: .parent.state} else null end),
    subIssuesSummary,
    labels: [.labels[].name],
    body,
    url
  }]'
```

---

## 2. Resumen compacto al consumir un issue

Extrae título, estado, padre, progreso de sub-issues, bloqueadores abiertos y
cantidad de comentarios:

```bash
gh issue view <NUMERO> \
  --json number,title,state,labels,parent,subIssuesSummary,blockedBy,comments,url \
  -q '{
    number,
    title,
    state,
    url,
    labels: [.labels[].name],
    parent: (if .parent then {number: .parent.number, title: .parent.title, state: .parent.state} else null end),
    subIssuesSummary,
    openBlockers: [.blockedBy.nodes[] | select(.state == "OPEN") | {number, title}],
    commentsCount: (.comments | length)
  }'
```

---

## 3. Listar issues abiertos sin bloqueadores abiertos (Listos para trabajar)

Útil para que un agente seleccione la siguiente tarea desbloqueada:

```bash
gh issue list --state open --limit 50 \
  --json number,title,labels,assignees,blockedBy,url \
  -q '[.[] | select(([.blockedBy.nodes[] | select(.state == "OPEN")] | length) == 0) | {
    number,
    title,
    labels: [.labels[].name],
    assignees: [.assignees[].login],
    url
  }]'
```

---

## 4. Leer título, cuerpo y comentarios antes de editar o sobrescribir

```bash
gh issue view <NUMERO> --json number,title,body,comments -q '{
  number,
  title,
  body,
  comments: [.comments[] | {
    author: .author.login,
    createdAt,
    body
  }]
}'
```

---

## 5. Ver árbol de sub-issues pendientes de un issue padre

```bash
gh issue view <NUMERO_PADRE> --json number,title,subIssues,subIssuesSummary -q '{
  parent: {number, title},
  summary: .subIssuesSummary,
  pendingSubIssues: [.subIssues.nodes[] | select(.state == "OPEN") | {number, title, url}]
}'
```

---

## 6. Detectar posibles duplicados antes de crear un issue

```bash
REPO="$(gh repo view --json nameWithOwner -q .nameWithOwner)"
gh search issues "palabras clave" --repo "$REPO" --limit 10 \
  --json number,title,state,url \
  -q '.[] | "#\(.number) [\(.state)] \(.title) -> \(.url)"'
```
