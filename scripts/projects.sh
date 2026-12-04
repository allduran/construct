#!/bin/sh
# Proyectos para la pestaña PROYECTOS del launcher.
# Una línea por proyecto, separada por tabuladores:
#   tipo  nombre  ruta  segundos-unix  extra
# tipo: unity · blender · obsidian · code (carpeta con .git) · dir (otra carpeta de ~/Projects)
# Solo se ejecuta al abrir la pestaña: lee archivos de estado, no vigila nada.

projects="$HOME/Projects"
mtime() { stat -c %Y -- "$1" 2>/dev/null || echo 0; }

# ── Unity Hub: título, ruta, última modificación (ms) y versión del editor ──
hub="$HOME/.config/unityhub/projects-v1.json"
[ -f "$hub" ] && jq -r '.data[]? | ["unity", .title, .path, ((.lastModified | tonumber? // 0) / 1000 | floor), .version] | @tsv' "$hub" 2>/dev/null

# ── Blender: recientes de todas las versiones, sin repetir y solo si existen ──
for f in "$HOME"/.config/blender/*/config/recent-files.txt; do
    [ -f "$f" ] && cat "$f"
done | awk '!seen[$0]++' | while IFS= read -r b; do
    [ -f "$b" ] && printf 'blender\t%s\t%s\t%s\t\n' "$(basename "$b" .blend)" "$b" "$(mtime "$b")"
done

# ── Obsidian: bóvedas con la última vez que se abrieron (ts en ms) ──
obs="$HOME/.config/obsidian/obsidian.json"
[ -f "$obs" ] && jq -r '.vaults[]? | ["obsidian", (.path | split("/") | last), .path, ((.ts // 0) / 1000 | floor), ""] | @tsv' "$obs" 2>/dev/null

# ── ~/Projects: carpetas de primer nivel (Unity y Blender ya salen arriba por proyecto) ──
for d in "$projects"/*/; do
    d=${d%/}
    n=$(basename "$d")
    case "$n" in Unity | Blender) continue ;; esac
    if [ -e "$d/.git" ]; then
        # Último cambio real: el índice de git se toca en cada add/commit/checkout
        t=$(mtime "$d/.git/index")
        [ "$t" = 0 ] && t=$(mtime "$d")
        printf 'code\t%s\t%s\t%s\t\n' "$n" "$d" "$t"
    else
        printf 'dir\t%s\t%s\t%s\t\n' "$n" "$d" "$(mtime "$d")"
    fi
done
