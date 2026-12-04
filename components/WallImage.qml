import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import qs.common

// Imagen con los filtros de construct.
// filter: 0 ORIGINAL · 1 TINTE · 2 FÓSFORO · 3 TERMINAL · intensity: 0–1
Item {
    id: root
    property url source
    property int filter: 2
    property real intensity: 0.85
    property color tint: Theme.accent
    readonly property alias status: img.status

    readonly property real k: filter === 0 ? 0 : intensity

    Image {
        id: img
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        // No cargar hasta conocer el tamaño (sourceSize 0 = decodificar a resolución completa).
        // Con ancho y alto + PreserveAspectCrop, Qt escala para cubrir: 1920x1080 → ~8 MB.
        source: root.width > 0 && root.height > 0 ? root.source : ""
        sourceSize: Qt.size(Math.ceil(root.width), Math.ceil(root.height))
        visible: root.filter === 0
    }

    MultiEffect {
        anchors.fill: parent
        source: img
        visible: root.filter !== 0 && img.status === Image.Ready
        // TINTE: algo de color original + velo · FÓSFORO/TERMINAL: gris → acento
        saturation: root.filter === 1 ? -0.5 * root.k : -root.k
        contrast: root.filter >= 2 ? 0.25 * root.k : 0
        brightness: root.filter >= 2 ? 0.05 * root.k : 0
        colorization: root.filter === 1 ? 0.55 * root.k : root.k
        colorizationColor: root.tint
    }

    // TERMINAL: scanlines + viñeta CRT, solo si esta capa tiene imagen
    Loader {
        anchors.fill: parent
        active: root.filter === 3 && root.source != ""
        opacity: root.k
        sourceComponent: Item {
            // Mismas líneas que Scanlines (1 px negro cada 3 px), pero con un mosaico de 1×3:
            // sin Canvas a pantalla completa (~8 MB de imagen + su textura por monitor)
            Image {
                anchors.fill: parent
                visible: Theme.scanlines
                source: Qt.resolvedUrl("../assets/scanline.png")
                fillMode: Image.Tile
                verticalAlignment: Image.AlignTop      // líneas en y = 0, 3, 6… como el Canvas
                horizontalAlignment: Image.AlignLeft
                smooth: false
                opacity: 0.35
            }
            Shape {
                anchors.fill: parent
                ShapePath {
                    strokeWidth: 0
                    strokeColor: "transparent"
                    fillGradient: RadialGradient {
                        centerX: root.width / 2
                        centerY: root.height / 2
                        focalX: centerX
                        focalY: centerY
                        centerRadius: Math.max(root.width, root.height) * 0.7
                        GradientStop {
                            position: 0.55
                            color: "transparent"
                        }
                        GradientStop {
                            position: 1.0
                            color: Qt.rgba(0, 0, 0, 0.75)
                        }
                    }
                    PathRectangle {
                        width: root.width
                        height: root.height
                    }
                }
            }
        }
    }
}
