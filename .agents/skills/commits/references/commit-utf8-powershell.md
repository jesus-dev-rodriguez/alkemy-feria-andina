# Commit UTF-8 en PowerShell

En Windows PowerShell, enviar mensajes con tildes (`á, é, í, ó, ú`) o `ñ` por tubería (`| git commit -F -`) usa `$OutputEncoding`, lo que puede corromper caracteres antes de llegar a Git.

Usa siempre un archivo temporal codificado en **UTF-8 sin BOM** y un *here-string* literal (`@' ... '@`) para evitar expansión de variables o backticks:

```powershell
$msg = @'
feat(producto): agregar validación de stock mínimo

Impide registrar productos con stock negativo al persistir en SQL.
'@

$f = [IO.Path]::GetTempFileName()
[IO.File]::WriteAllText($f, $msg, [Text.UTF8Encoding]::new($false))
try {
  git commit -F $f
} finally {
  Remove-Item $f -ErrorAction SilentlyContinue
}
```

## Verificación de tildes en PowerShell

Antes de revisar `git log`, ajusta la codificación de consola para inspeccionar el mensaje sin falsos `?`:

```powershell
[Console]::OutputEncoding = [Text.Encoding]::UTF8
git log -n 1 --format=fuller
```
