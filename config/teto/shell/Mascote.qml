import QtQuick
import Quickshell

// Teto na barra de progresso: anda com a musica, pula na batida, canta quando fica alto e dorme no pause. Clique: baguete
Item {
    id: t
    property bool tocando: false
    property var barras: []
    property string musica: ""
    property string cara: "idle"
    property int comendo: 0
    readonly property string pasta: "file://" + Quickshell.env("HOME") + "/.config/teto/sprites/"
    readonly property bool natal: { const d = new Date(); return d.getMonth() === 11 && (d.getDate() === 24 || d.getDate() === 25) }
    property real media: 0
    width: 58; height: 62

    onBarrasChanged: {
        if (!tocando || barras.length < 12) return
        const grave = barras.slice(0, 10).reduce((a, b) => a + b, 0) / 10
        if (grave > media * 1.25 && grave > 12 && !pulo.running) pulo.restart() // batida: grave bem acima da media recente
        media = media * 0.92 + grave * 0.08
    }
    onMusicaChanged: if (musica !== "") { cara = "wink"; troca.interval = 1200; troca.restart() }
    onTocandoChanged: { comendo = 0; troca.interval = 1; troca.restart() }

    Timer {
        id: troca
        running: true; repeat: true; interval: 400
        onTriggered: {
            const alto = t.barras.length ? t.barras.reduce((a, b) => a + b, 0) / t.barras.length : 0
            if (t.comendo > 0) { t.comendo--; t.cara = t.cara === "eat" ? "chew" : "eat"; interval = 260 }
            else if (!t.tocando) { t.cara = "sleep"; interval = 2000 }
            else if (t.cara === "idle" && Math.random() < 0.12) { t.cara = "blink"; interval = 130 }
            else if (alto > 22) { t.cara = t.cara === "cheer" ? "happy" : "cheer"; interval = 380 }
            else { t.cara = "idle"; interval = 500 }
        }
    }
    Item {
        id: corpo
        width: 58; height: 62
        Image { anchors.fill: parent; smooth: false; source: t.pasta + t.cara + ".png" }
        Image { anchors.fill: parent; smooth: false; visible: t.natal; source: t.pasta + "gorro.png" }
        SequentialAnimation {
            id: pulo
            NumberAnimation { target: corpo; property: "y"; to: -7; duration: 80; easing.type: Easing.OutQuad }
            NumberAnimation { target: corpo; property: "y"; to: 0; duration: 120; easing.type: Easing.InQuad }
        }
    }
    Text {
        id: z
        visible: !t.tocando && t.comendo === 0
        text: "z"; color: Tema.cinza; font { family: Tema.fonte; pixelSize: 12; weight: 700 }
        x: 50
        SequentialAnimation on y {
            running: z.visible; loops: 3 // para sozinho: nao gasta bateria com a musica pausada
            NumberAnimation { from: 14; to: -4; duration: 1600 }
        }
    }
    MouseArea { anchors { fill: parent; bottomMargin: 8 } cursorShape: Qt.PointingHandCursor; onClicked: { t.comendo = 10; t.cara = "eat"; troca.interval = 260; troca.restart() } }
}
