import QtQuick

Rectangle {
    id: b
    property string texto
    property bool ativo: false
    property bool forte: false
    property int tamanho: 12
    signal clicado
    implicitHeight: 30
    implicitWidth: t.implicitWidth + 24
    opacity: enabled ? 1 : 0.4
    color: ativo || forte ? (m.containsMouse ? "#ee5a50" : Tema.teto) : m.containsMouse ? Tema.linha : "transparent"
    border.width: 1
    border.color: ativo || forte ? Tema.teto : Tema.linha
    Text {
        id: t
        anchors.centerIn: parent
        text: b.texto
        color: b.ativo || b.forte ? Tema.tinta : Tema.osso
        font { family: Tema.fonte; pixelSize: b.tamanho; weight: 700 }
    }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicado() }
}
