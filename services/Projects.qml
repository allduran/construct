pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Proyectos para la pestaña PROYECTOS del launcher: Unity, .blend recientes,
// bóvedas de Obsidian y carpetas de ~/Projects (scripts/projects.sh).
// Se lee al pedirlo (refresh), no se vigila nada: en reposo no cuesta.
// Uso: Projects.refresh() al entrar en la pestaña · Projects.search("rav")
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string script: Quickshell.shellDir + "/scripts/projects.sh"

    // [{ kind, name, path, time, extra }] tal cual los da el script
    property var list: []
    property bool loading: false

    // { "<ruta>": { count, last } }: lo que abres desde aquí sube en la lista
    readonly property var usage: store_.usage

    // Cómo se presenta y se abre cada tipo
    readonly property var kinds: ({
            unity: {
                hint: "UNITY",
                abbr: "U",
                icon: "unityhub"
            },
            blender: {
                hint: "BLENDER",
                abbr: "B",
                icon: "blender"
            },
            obsidian: {
                hint: "OBSIDIAN",
                abbr: "O",
                icon: "obsidian"
            },
            code: {
                hint: "CÓDIGO",
                abbr: "</>",
                icon: "vscodium"
            },
            dir: {
                hint: "CARPETA",
                abbr: "DIR",
                icon: ""
            }
        })

    function refresh(): void {
        if (proc.running)
            return;
        loading = true;
        proc.running = true;
    }

    // Más reciente entre lo que dice la app (o el disco) y la última vez que se abrió desde aquí
    function recency(p): real {
        return Math.max(p.time * 1000, usage[p.path]?.last ?? 0);
    }

    function search(query: string): var {
        const q = query.trim().replace(/^@/, "").trim().toLowerCase();
        let out;
        if (!q)
            out = [...list].sort((a, b) => recency(b) - recency(a));
        else
            out = list.map(p => ({
                        p,
                        s: score(p, q)
                    })).filter(r => r.s > 0).sort((x, y) => y.s - x.s || recency(y.p) - recency(x.p)).map(r => r.p);
        return out.slice(0, 60).map(toItem);
    }

    // Nombre > palabra del nombre > ruta > letras en orden
    function score(p, q: string): int {
        const name = p.name.toLowerCase();
        if (name.startsWith(q))
            return 100;
        if (name.split(/[\s\-_.]+/).some(w => w.startsWith(q)))
            return 80;
        if (name.includes(q))
            return 60;
        if (p.path.toLowerCase().includes(q) || kinds[p.kind].hint.toLowerCase().startsWith(q))
            return 40;
        let i = 0;
        for (const c of name)
            if (c === q[i] && ++i === q.length)
                return 20;
        return 0;
    }

    // 1793043656000 → "hace 14 min"
    function ago(t: real): string {
        if (!t)
            return "";
        const m = Math.floor((Date.now() - t) / 60000);
        return m < 1 ? "ahora" : m < 60 ? `hace ${m} min` : m < 1440 ? `hace ${Math.floor(m / 60)} h` : `hace ${Math.floor(m / 1440)} d`;
    }

    // Normaliza al formato del launcher: { name, sub, icon, abbr, hint, run, alt }
    function toItem(p): var {
        const k = kinds[p.kind];
        const where = p.path.replace(home, "~");
        const bits = [where];
        if (p.kind === "unity" && p.extra)
            bits.push(p.extra);
        const when = ago(recency(p));
        if (when)
            bits.push(when);
        return {
            name: p.name,
            sub: bits.join(" · "),
            icon: k.icon ? Quickshell.iconPath(k.icon, true) : "",
            abbr: k.abbr,
            hint: k.hint,
            run: () => open(p),
            alt: () => openFolder(p)        // ⇧↵: la carpeta en Operator
        };
    }

    function open(p): void {
        note(p.path);
        switch (p.kind) {
        case "unity":
            // El editor de la versión del proyecto si está instalado; si no, Unity Hub
            Quickshell.execDetached(["sh", "-c", 'e="$HOME/Unity/Hub/Editor/$2/Editor/Unity"; if [ -x "$e" ]; then exec "$e" -projectPath "$1"; else exec unityhub; fi', "sh", p.path, p.extra]);
            break;
        case "blender":
            Quickshell.execDetached(["blender", p.path]);
            break;
        case "obsidian":
            Quickshell.execDetached(["xdg-open", "obsidian://open?vault=" + encodeURIComponent(p.name)]);
            break;
        case "code":
            Quickshell.execDetached(["codium", p.path]);
            break;
        default:
            Files.open(p.path, true);
        }
    }

    function openFolder(p): void {
        note(p.path);
        // Un .blend se abre en su carpeta
        Files.open(p.kind === "blender" ? p.path.replace(/\/[^/]*$/, "") : p.path, true);
    }

    function note(path: string): void {
        const prev = usage[path] ?? {
            count: 0,
            last: 0
        };
        // Objeto nuevo (no mutar): así la propiedad avisa del cambio
        store_.usage = Object.assign({}, usage, {
            [path]: {
                count: prev.count + 1,
                last: Date.now()
            }
        });
        store.writeAdapter();
    }

    Process {
        id: proc
        command: ["sh", root.script]
        stdout: StdioCollector {
            onStreamFinished: {
                root.list = text.split("\n").filter(l => l.includes("\t")).map(l => {
                    const [kind, name, path, time, extra] = l.split("\t");
                    return {
                        kind,
                        name,
                        path,
                        time: Number(time) || 0,
                        extra: extra ?? ""
                    };
                }).filter(p => root.kinds[p.kind]);
                root.loading = false;
            }
        }
    }

    // ── Persistencia: ~/.local/state/quickshell/by-shell/…/projects.json ──
    FileView {
        id: store
        path: Quickshell.statePath("projects.json")
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: store_
            property var usage: ({})
        }
    }
}
