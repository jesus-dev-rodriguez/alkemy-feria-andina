# Granularización No Interactiva por Archivo

Usa estas técnicas cuando un único archivo contenga cambios de distinta naturaleza o un volumen grande que deba dividirse en múltiples commits atómicos. **Nunca uses `git add -p` ni `git add -i`**.

## Caso A: Archivo trackeado con hunks separados

1. Inspecciona los bloques con `git diff -U3 -- "<ruta>"` (copia verbatim la cabecera `diff --git` si la ruta tiene espacios o tildes).
2. Aplica **solo al staging** el hunk del commit actual mediante parche unificado, conservando sus líneas de contexto intactas (si dos cambios comparten líneas contiguas o el mismo hunk, pasa al Caso B):
   ```bash
   git apply --cached --recount --unidiff-zero - <<'EOF'
   diff --git a/<ruta> b/<ruta>
   --- a/<ruta>
   +++ b/<ruta>
   @@ -10,6 +10,9 @@
   ...
   EOF
   ```
   (`--recount` recalcula conteos `@@ ... @@` si recortaste bloques; `--unidiff-zero` evita rechazo si usaste `-U0`).
3. Verifica antes de commitear: `git diff --cached -- "<ruta>"` (entra al commit) y `git diff -- "<ruta>"` (queda en el working tree).

## Caso B: Cambios mezclados en un mismo hunk o archivo nuevo (`untracked`) grande

Respalda la versión final en la base de objetos de Git sin depender de archivos externos ni variables de entorno entre comandos:

1. Guarda el estado final completo y **anota el hash `<BLOB>`** que imprime por salida estándar:
   ```bash
   git hash-object -w -- "<ruta>"
   ```
   *(Usa el `<BLOB>` literal en los pasos siguientes; no confíes en variables de shell si cada comando corre en una sesión nueva).*
2. Vuelve a la base:
   - Si el archivo ya estaba trackeado: `git checkout HEAD -- "<ruta>"`
   - Si es nuevo (`untracked`): deja solo la estructura inicial del primer commit en `"<ruta>"`.
3. Construye los commits en orden lógico (`crear` → `agregar` → `corregir` / `refactorizar`):
   - Aplica en `"<ruta>"` solo el bloque actual, verifica, ejecuta `git add -- "<ruta>"` y `git commit -F - <<'EOF'`.
4. Para el último commit, valida que el objeto exista y restaura el archivo sin redirecciones `>` (seguro en Bash y PowerShell; usa modo `100755` si el archivo era ejecutable):
   ```bash
   git cat-file -e "<BLOB>" && git update-index --cacheinfo 100644,"<BLOB>","<ruta>" && git checkout-index -f -- "<ruta>"
   ```
   Tras el commit final, verifica integridad byte a byte con `<ruta>` desde la raíz del repo (debe salir vacía):
   ```bash
   git diff "<BLOB>" "HEAD:<ruta>"
   ```
