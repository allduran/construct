import QtQuick
import qs.common

// Lluvia de katakana estilo Matrix.
// Solo anima mientras running && visible: cerrada, no consume nada.
// Se pinta a 1/'downscale' de resolución y se escala sin suavizado (píxel duro):
// con 2, cuatro veces menos píxeles por fotograma.
// Los glifos se rasterizan una sola vez en un atlas (fila 0: estela, fila 1: cabeza)
// y cada fotograma solo copia celdas con drawImage: fillText maqueta el texto en cada llamada.
Item {
    id: root

    property bool running: Theme.rain
    property int fontSize: 20                   // tamaño en pantalla
    property int fps: 15
    property int downscale: 2
    property color color: Theme.accent          // estela
    property color headColor: Theme.textBright  // carácter que cae
    property color background: Theme.bg
    property real fade: 0.08      // cuánto se borra por fotograma: más alto = estela más corta
    property real density: 0.975  // más alto = las columnas tardan más en reiniciar

    readonly property string glyphs: "ｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾄﾅﾆﾇﾈﾊﾋﾌﾍﾎﾏﾐﾑﾒﾓﾔﾕﾗﾘﾜ0123456789:.=*+<>¦"
    readonly property int fs: Math.max(4, Math.round(fontSize / downscale))

    // Atlas: se pinta una vez (y de nuevo si cambian colores, fuente o tamaño)
    property var atlasData: null
    readonly property bool animating: running && visible && !Theme.gameMode

    Canvas {
        id: atlas
        // Necesita estar en la escena para pintarse; invisible a la vista
        opacity: 0
        enabled: false
        width: root.glyphs.length * root.fs
        height: 2 * root.fs
        function refresh(): void {
            root.atlasData = null;
            if (available)
                requestPaint();
        }
        onWidthChanged: refresh()
        Connections {
            target: root
            function onColorChanged() { atlas.refresh(); }
            function onHeadColorChanged() { atlas.refresh(); }
        }
        Connections {
            target: Theme
            function onFontKanaChanged() { atlas.refresh(); }
        }
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.font = `${root.fs}px "${Theme.fontKana}"`;
            ctx.textBaseline = "top";
            for (let i = 0; i < root.glyphs.length; i++) {
                ctx.fillStyle = root.color;
                ctx.fillText(root.glyphs[i], i * root.fs, 0);
                ctx.fillStyle = root.headColor;
                ctx.fillText(root.glyphs[i], i * root.fs, root.fs);
            }
        }
        // Fuera del manejador: getImageData dentro de onPainted vuelve a emitir painted
        onPainted: Qt.callLater(grab)
        function grab(): void {
            if (!root.atlasData)
                root.atlasData = getContext("2d").getImageData(0, 0, width, height);
        }
    }

    Canvas {
        id: canvas
        width: Math.ceil(root.width / root.downscale)
        height: Math.ceil(root.height / root.downscale)
        scale: root.downscale
        transformOrigin: Item.TopLeft
        smooth: false

        // Fila actual de cada columna (negativa = aún no ha entrado en pantalla)
        property var drops: []

        onWidthChanged: drops = []    // fuerza a recalcular columnas en el próximo fotograma
        onHeightChanged: drops = []

        onPaint: {
            const ctx = getContext("2d");
            const fs = root.fs;
            const cols = Math.ceil(width / fs);
            const bg = root.background;
            const a = root.atlasData;
            if (!a)
                return;
            const n = root.glyphs.length;

            // Primer fotograma (o cambio de tamaño): fondo sólido y columnas escalonadas
            if (drops.length !== cols) {
                drops = Array.from({
                    length: cols
                }, () => -Math.floor(Math.random() * height / fs));
                ctx.globalAlpha = 1;
                ctx.fillStyle = bg;
                ctx.fillRect(0, 0, width, height);
            }

            // Velo semitransparente: lo dibujado antes se va oscureciendo → estela
            ctx.globalAlpha = root.fade;
            ctx.fillStyle = bg;
            ctx.fillRect(0, 0, width, height);
            ctx.globalAlpha = 1;
            ctx.fillStyle = bg;

            for (let i = 0; i < cols; i++) {
                const x = i * fs;
                const y = drops[i] * fs;

                if (y >= 0) {
                    // La cabeza anterior pasa a ser estela (con otro carácter: parpadeo)
                    ctx.fillRect(x, y - fs, fs, fs);
                    ctx.drawImage(a, Math.floor(Math.random() * n) * fs, 0, fs, fs, x, y - fs, fs, fs);
                    // Nueva cabeza brillante
                    ctx.drawImage(a, Math.floor(Math.random() * n) * fs, fs, fs, fs, x, y, fs, fs);
                }

                drops[i]++;
                // Al salir por abajo, reinicia arriba con algo de azar
                if (y > height && Math.random() > root.density)
                    drops[i] = 0;
            }
        }
    }

    Timer {
        interval: 1000 / root.fps
        running: root.animating
        repeat: true
        onTriggered: {
            if (!root.atlasData && atlas.available)
                atlas.requestPaint();
            canvas.requestPaint();
        }
    }
}
