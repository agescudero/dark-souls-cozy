# Hook PreToolUse de Claude Code (ver .claude/settings.json): aplica dos reglas del protocolo de lectura de CLAUDE.md.
#   1. Read: un archivo de código de más de 400 líneas no se lee entero (hay que dar offset y limit).
#   2. Grep: no se busca desde la raíz del repo (hay que acotar «path» a una carpeta).
# A prueba de fallos: ante cualquier error del propio script, deja pasar la llamada (sale con 0). Solo bloquea
# (sale con 2 y explica por qué en la salida de error) cuando está seguro.
# Cada bloqueo se anota en .claude/hooks/bloqueos.log (no se versiona): sirve para ver dónde falla el índice.

$ErrorActionPreference = 'Stop'
try {
    [Console]::InputEncoding = [System.Text.Encoding]::UTF8
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $entrada = [Console]::In.ReadToEnd() | ConvertFrom-Json
    $herramienta = [string]$entrada.tool_name
    $datos = $entrada.tool_input
    $cwd = [string]$entrada.cwd
    if (-not $cwd) { $cwd = (Get-Location).Path }

    function Registrar([string]$texto) {
        try {
            $log = Join-Path $PSScriptRoot 'bloqueos.log'
            Add-Content -LiteralPath $log -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm') + "  " + $texto) -Encoding UTF8
        } catch { }
    }

    function Bloquear([string]$mensaje, [string]$registro) {
        Registrar $registro
        [Console]::Error.WriteLine($mensaje)
        exit 2
    }

    function Ruta([string]$p) {
        if (-not $p) { return $cwd }
        if ([System.IO.Path]::IsPathRooted($p)) { return $p }
        return (Join-Path $cwd $p)
    }

    if ($herramienta -eq 'Read') {
        if ($datos.offset -or $datos.limit) { exit 0 }
        $archivo = Ruta ([string]$datos.file_path)
        $ext = [System.IO.Path]::GetExtension($archivo).ToLowerInvariant()
        $codigo = @('.gd', '.py', '.tscn', '.gdshader', '.gdshaderinc', '.csv')
        if ($codigo -notcontains $ext) { exit 0 }
        if (-not (Test-Path -LiteralPath $archivo -PathType Leaf)) { exit 0 }
        $lineas = 0
        foreach ($l in [System.IO.File]::ReadLines($archivo)) { $lineas++ }
        if ($lineas -gt 400) {
            $nombre = [System.IO.Path]::GetFileName($archivo)
            Bloquear ("$nombre tiene $lineas líneas: no se lee entero (protocolo de lectura de CLAUDE.md). " +
                "Mira en su ficha de ia/conocimiento/estructura/ qué función o sección necesitas, localízala con Grep " +
                "(-n) en ese archivo y vuelve a leer con offset y limit. Si de verdad hace falta todo, léelo por tramos.") `
                ("Read entero: $archivo ($lineas líneas)")
        }
        exit 0
    }

    if ($herramienta -eq 'Grep') {
        $dir = Ruta ([string]$datos.path)
        if ((Test-Path -LiteralPath (Join-Path $dir 'CLAUDE.md')) -and (Test-Path -LiteralPath (Join-Path $dir 'juego'))) {
            Bloquear ("Búsqueda desde la raíz del repo: antes, los índices de ia/conocimiento/ (protocolo de lectura de " +
                "CLAUDE.md). Acota «path» a la carpeta que diga la ficha (p. ej. juego/scripts/personajes). Si el índice " +
                "no responde, busca en juego/ o en arte/ y, al terminar, añade a la ficha o al índice lo que faltaba.") `
                ("Grep en la raíz: «" + [string]$datos.pattern + "»")
        }
        exit 0
    }
    exit 0
} catch {
    exit 0
}
