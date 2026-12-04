pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick

// Límite de carga de la batería (charge_control_end_threshold, p. ej. ASUS).
// Cargar solo hasta el 80 % alarga la vida de una batería que pasa mucho tiempo enchufada.
// Escribir el archivo exige la regla udev de hooks/90-construct-battery.rules.
// Algunas BIOS lo devuelven al 100 % al reiniciar: se vuelve a aplicar al arrancar
// y al enchufar o desenchufar (evento de UPower, sin sondeo).
Singleton {
    id: root

    readonly property int cap: 80                   // tope cuando está activado

    property string path: ""                         // vacío: el portátil no lo admite
    readonly property bool available: path !== ""
    property bool writable: false                    // false: falta instalar la regla udev
    property int current: 100                        // valor que tiene ahora el kernel

    readonly property bool enabled: Settings.chargeLimit > 0
    readonly property int wanted: enabled ? Settings.chargeLimit : 100
    readonly property bool active: available && current < 100

    function setEnabled(on: bool): void {
        Settings.setChargeLimit(on ? cap : 0);
        apply();
    }

    // Lee el valor real y, si no es el que toca, lo escribe (una sola vez por llamada:
    // sin permiso, la relectura no vuelve a intentarlo en bucle)
    property bool _armed: false
    function apply(): void {
        if (!available || !Settings.loaded)
            return;
        _armed = true;
        threshold.reload();
    }

    // Busca la batería con límite y si se puede escribir (una vez, al arrancar)
    Process {
        running: true
        command: ["sh", "-c", 'for f in /sys/class/power_supply/BAT*/charge_control_end_threshold; do [ -e "$f" ] || continue; echo "$f"; [ -w "$f" ] && echo w; break; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.trim().split("\n");
                root.writable = l[1] === "w";
                root.path = l[0] ?? "";
                root.apply();
            }
        }
    }

    FileView {
        id: threshold
        path: root.path
        onLoaded: {
            root.current = Number(text().trim()) || 100;
            if (root._armed && root.current !== root.wanted && root.writable) {
                root._armed = false;
                writer.command = ["sh", "-c", 'echo "$1" > "$2"', "sh", String(root.wanted), root.path];
                writer.running = true;
            } else {
                root._armed = false;
            }
        }
    }

    Process {
        id: writer
        onExited: threshold.reload()                 // confirmar lo que quedó puesto
    }

    Connections {
        target: Settings
        function onLoadedChanged() {
            root.apply();
        }
    }
    Connections {
        target: UPower
        function onOnBatteryChanged() {
            root.apply();
        }
    }
}
