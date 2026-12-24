//@ pragma UseQApplication
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Seletor de wallpaper com recorte. Fecha por completo ao sair. Abrir: teto-wall janela
ShellRoot {
    id: raiz
    readonly property string cmd: Quickshell.env("HOME") + "/.config/teto/bin/teto-wall"
    readonly property real proporcaoTela: janela.screen ? janela.screen.width / janela.screen.height : 16 / 9
    property bool editando: false
    property bool ocupado: false
    property string aviso: ""
    property string atual: lista.currentIndex >= 0 && lista.currentIndex < fotos.count ? fotos.get(lista.currentIndex).arquivo : ""

    // edicao: giro em graus, espelhos, escurecer 0-0.7, recorte em fracoes da imagem ja girada
    property int giro: 0
    property bool espH: false
    property bool espV: false
    property real escuro: 0
    property bool livre: false
    property rect corte: Qt.rect(0, 0, 1, 1)
    property bool posicionar: false

    ListModel { id: fotos }

    function limpa() { giro = 0; espH = espV = false; escuro = 0; livre = false; enquadra() }
    function enquadra() { // maior recorte centrado no formato da tela
        if (palco.iw <= 0) return
        const r = palco.iw / palco.ih, p = proporcaoTela
        const w = r > p ? p / r : 1, h = r > p ? 1 : r / p
        corte = Qt.rect((1 - w) / 2, (1 - h) / 2, w, h)
    }
    function edita() { if (atual === "" || foto.status !== Image.Ready) return; editando = true; limpa() }
    function usa() { if (atual !== "") roda([cmd, atual], true) }
    function salva() {
        const c = corte
        roda([cmd, "recortar", atual, String(giro), espH ? "1" : "0", espV ? "1" : "0", (escuro * 100).toFixed(0),
              c.x.toFixed(5), c.y.toFixed(5), c.width.toFixed(5), c.height.toFixed(5)], true)
    }
    function roda(c, fecha) { if (ocupado) return; ocupado = true; aviso = "aplicando..."; acao.command = c; acao.running = true }

    Process {
        running: true
        command: [raiz.cmd, "lista"]
        stdout: SplitParser {
            onRead: linha => {
                const p = linha.split("\t")
                if (p.length < 4) return
                fotos.append({ arquivo: p[1], mini: p[2], tamanho: p[3], emUso: p[0] === "1" })
                if (p[0] === "1") lista.currentIndex = fotos.count - 1
            }
        }
    }
    Process {
        id: acao
        stderr: StdioCollector { id: erro }
        onExited: codigo => {
            raiz.ocupado = false
            if (codigo === 0) Qt.quit()
            else raiz.aviso = "nao deu certo: " + erro.text.trim().split("\n").pop()
        }
    }

    PanelWindow {
        id: janela
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Normal
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "teto-wallpaper"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: "#a00d0c12"

        MouseArea { anchors.fill: parent; onClicked: if (!raiz.ocupado) Qt.quit() }

        Rectangle {
            id: caixa
            anchors { fill: parent; margins: 28 }
            color: Tema.tinta
            border { width: 2; color: Tema.teto }
            focus: true
            MouseArea { anchors.fill: parent }

            Keys.onPressed: e => {
                e.accepted = true
                if (e.key === Qt.Key_Escape) { if (raiz.editando) raiz.editando = false; else Qt.quit() }
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { if (raiz.editando) raiz.salva(); else raiz.usa() }
                else if (raiz.editando) {
                    if (e.key === Qt.Key_R) { raiz.giro = (raiz.giro + 90) % 360; raiz.enquadra() }
                    else e.accepted = false
                }
                else if (e.key === Qt.Key_Down || e.key === Qt.Key_J) lista.incrementCurrentIndex()
                else if (e.key === Qt.Key_Up || e.key === Qt.Key_K) lista.decrementCurrentIndex()
                else if (e.key === Qt.Key_E) raiz.edita()
                else e.accepted = false
            }

            // ---- lista ----
            Item {
                id: lado
                anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 2 }
                width: 226
                visible: !raiz.editando
                Text {
                    id: titulo
                    x: 14; y: 12
                    text: "wallpaper"
                    color: Tema.teto
                    font { family: Tema.fonte; pixelSize: 13; weight: 800 }
                }
                Text {
                    anchors { right: parent.right; rightMargin: 14; baseline: titulo.baseline }
                    text: (lista.currentIndex + 1) + "/" + fotos.count
                    color: Tema.cinza
                    font { family: Tema.fonte; pixelSize: 12 }
                }
                ListView {
                    id: lista
                    anchors { fill: parent; topMargin: 40; bottomMargin: 6 }
                    clip: true
                    model: fotos
                    highlightMoveDuration: 90
                    preferredHighlightBegin: 60; preferredHighlightEnd: height - 60
                    highlightRangeMode: ListView.ApplyRange
                    delegate: Rectangle {
                        required property int index
                        required property string arquivo
                        required property string mini
                        required property bool emUso
                        width: lista.width; height: 122
                        color: ListView.isCurrentItem ? Tema.linha : ma.containsMouse ? "#1a1922" : "transparent"
                        Rectangle { width: 3; height: parent.height; color: Tema.teto; visible: parent.ListView.isCurrentItem }
                        Image { x: 14; y: 8; width: 160; height: 90; source: "file://" + parent.mini; asynchronous: true; smooth: true }
                        Text {
                            x: 14; y: 101; width: parent.width - 28
                            text: (parent.emUso ? "● " : "") + parent.arquivo.split("/").pop()
                            color: parent.emUso ? Tema.teto : Tema.cinza
                            elide: Text.ElideMiddle
                            font { family: Tema.fonte; pixelSize: 11 }
                        }
                        MouseArea {
                            id: ma
                            anchors.fill: parent; hoverEnabled: true
                            onClicked: lista.currentIndex = parent.index
                            onDoubleClicked: raiz.usa()
                        }
                    }
                }
            }
            Rectangle { anchors { left: lado.right; top: parent.top; bottom: parent.bottom; margins: 2 } width: 1; color: Tema.linha; visible: lado.visible }

            // ---- previa e recorte ----
            Item {
                id: area
                anchors { left: raiz.editando ? parent.left : lado.right; right: raiz.editando ? painel.left : parent.right
                          top: parent.top; bottom: rodape.top; margins: 18 }
                Item {
                    id: palco // do tamanho exato da imagem ja girada
                    readonly property bool deitada: raiz.giro % 180 !== 0
                    readonly property real iw: deitada ? foto.implicitHeight : foto.implicitWidth
                    readonly property real ih: deitada ? foto.implicitWidth : foto.implicitHeight
                    readonly property real esc: iw > 0 ? Math.min(area.width / iw, area.height / ih) : 1
                    width: iw * esc; height: ih * esc
                    anchors.centerIn: parent
                    Item {
                        anchors.fill: parent
                        transform: Scale {
                            origin { x: palco.width / 2; y: palco.height / 2 }
                            xScale: raiz.editando && raiz.espH ? -1 : 1
                            yScale: raiz.editando && raiz.espV ? -1 : 1
                        }
                        Image {
                            id: foto
                            anchors.centerIn: parent
                            width: implicitWidth * palco.esc; height: implicitHeight * palco.esc
                            source: raiz.atual === "" ? "" : "file://" + raiz.atual
                            sourceSize: Qt.size(1366, 1366)
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true; autoTransform: true; cache: false
                            rotation: raiz.editando ? raiz.giro : 0
                        }
                    }
                    Rectangle { anchors.fill: parent; color: "black"; opacity: raiz.editando ? raiz.escuro : 0 }

                    Item { // recorte
                        id: rec
                        visible: raiz.editando
                        x: raiz.corte.x * palco.width; y: raiz.corte.y * palco.height
                        width: raiz.corte.width * palco.width; height: raiz.corte.height * palco.height
                        Rectangle { x: -rec.x; y: -rec.y; width: palco.width; height: rec.y; color: "#b00d0c12" }
                        Rectangle { x: -rec.x; y: rec.height; width: palco.width; height: palco.height - rec.y - rec.height; color: "#b00d0c12" }
                        Rectangle { x: -rec.x; y: 0; width: rec.x; height: rec.height; color: "#b00d0c12" }
                        Rectangle { x: rec.width; y: 0; width: palco.width - rec.x - rec.width; height: rec.height; color: "#b00d0c12" }
                        Repeater { // tercos
                            model: 2
                            Item {
                                required property int index
                                anchors.fill: parent
                                Rectangle { x: parent.width * (parent.index + 1) / 3; width: 1; height: parent.height; color: "#50ffffff" }
                                Rectangle { y: parent.height * (parent.index + 1) / 3; height: 1; width: parent.width; color: "#50ffffff" }
                            }
                        }
                        Rectangle { anchors.fill: parent; color: "transparent"; border { width: 2; color: Tema.teto } }
                        MouseArea { // mover
                            anchors.fill: parent
                            cursorShape: Qt.SizeAllCursor
                            property point p0; property rect c0
                            onPressed: m => { p0 = mapToItem(palco, m.x, m.y); c0 = raiz.corte }
                            onPositionChanged: m => {
                                const p = mapToItem(palco, m.x, m.y)
                                raiz.corte = Qt.rect(Math.max(0, Math.min(1 - c0.width, c0.x + (p.x - p0.x) / palco.width)),
                                                     Math.max(0, Math.min(1 - c0.height, c0.y + (p.y - p0.y) / palco.height)), c0.width, c0.height)
                            }
                            onWheel: w => { // roda = aproxima, mantendo o centro
                                const c = raiz.corte, f = w.angleDelta.y > 0 ? 0.94 : 1 / 0.94
                                const g = Math.min(f, 1 / c.width, 1 / c.height), k = Math.max(g, 0.1 / Math.min(c.width, c.height))
                                const nw = c.width * k, nh = c.height * k
                                raiz.corte = Qt.rect(Math.max(0, Math.min(1 - nw, c.x + (c.width - nw) / 2)),
                                                     Math.max(0, Math.min(1 - nh, c.y + (c.height - nh) / 2)), nw, nh)
                            }
                        }
                        Repeater { // cantos
                            model: 4
                            Rectangle {
                                required property int index
                                readonly property bool dir: index % 2 === 1
                                readonly property bool bai: index > 1
                                x: dir ? rec.width - 9 : -9; y: bai ? rec.height - 9 : -9
                                width: 18; height: 18; color: Tema.osso; border { width: 2; color: Tema.teto }
                                MouseArea {
                                    anchors { fill: parent; margins: -8 }
                                    cursorShape: parent.dir === parent.bai ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor
                                    property rect c0
                                    onPressed: c0 = raiz.corte
                                    onPositionChanged: m => {
                                        const p = mapToItem(palco, m.x, m.y)
                                        const ax = parent.dir ? c0.x : c0.x + c0.width, ay = parent.bai ? c0.y : c0.y + c0.height // canto fixo
                                        const mw = parent.dir ? 1 - ax : ax, mh = parent.bai ? 1 - ay : ay
                                        let w = Math.max(0.08, Math.min(mw, Math.abs(p.x / palco.width - ax)))
                                        let h = Math.max(0.08, Math.min(mh, Math.abs(p.y / palco.height - ay)))
                                        if (!raiz.livre) {
                                            const k = (palco.iw / palco.ih) / raiz.proporcaoTela // altura = largura * k
                                            w = Math.min(Math.max(w, h / k), mw, mh / k); h = w * k
                                        }
                                        raiz.corte = Qt.rect(parent.dir ? ax : ax - w, parent.bai ? ay : ay - h, w, h)
                                    }
                                }
                            }
                        }
                    }
                }
                Text {
                    anchors.centerIn: parent
                    visible: foto.status !== Image.Ready
                    text: foto.status === Image.Error ? "nao consegui abrir essa imagem" : fotos.count === 0 ? "nenhuma imagem na pasta" : "carregando..."
                    color: Tema.cinza
                    font { family: Tema.fonte; pixelSize: 13 }
                }
            }

            // ---- painel de edicao ----
            Rectangle {
                id: painel
                visible: raiz.editando
                anchors { right: parent.right; top: parent.top; bottom: rodape.top; margins: 2 }
                width: 250
                color: Tema.fundo
                component Rotulo: Text { color: Tema.teto; font { family: Tema.fonte; pixelSize: 12; weight: 800 } topPadding: 8 }
                ColumnLayout {
                    anchors { fill: parent; margins: 16 }
                    spacing: 8
                    Rotulo { text: "formato" }
                    RowLayout {
                        spacing: 6
                        Botao { Layout.fillWidth: true; texto: "tela"; ativo: !raiz.livre; onClicado: { raiz.livre = false; raiz.enquadra() } }
                        Botao { Layout.fillWidth: true; texto: "livre"; ativo: raiz.livre; onClicado: raiz.livre = true }
                    }
                    Rotulo { text: "girar" }
                    RowLayout {
                        spacing: 6
                        Botao { Layout.fillWidth: true; texto: "↺ esquerda"; onClicado: { raiz.giro = (raiz.giro + 270) % 360; raiz.enquadra() } }
                        Botao { Layout.fillWidth: true; texto: "↻ direita"; onClicado: { raiz.giro = (raiz.giro + 90) % 360; raiz.enquadra() } }
                    }
                    Rotulo { text: "espelhar" }
                    RowLayout {
                        spacing: 6
                        Botao { Layout.fillWidth: true; texto: "horizontal"; ativo: raiz.espH; onClicado: raiz.espH = !raiz.espH }
                        Botao { Layout.fillWidth: true; texto: "vertical"; ativo: raiz.espV; onClicado: raiz.espV = !raiz.espV }
                    }
                    Rotulo { text: "escurecer  " + Math.round(raiz.escuro * 100) + "%" }
                    Rectangle {
                        Layout.fillWidth: true; implicitHeight: 14; color: Tema.linha
                        Rectangle { width: parent.width * raiz.escuro / 0.7; height: parent.height; color: Tema.teto }
                        MouseArea {
                            anchors { fill: parent; margins: -6 }
                            function poe(x) { raiz.escuro = Math.max(0, Math.min(0.7, (x - 6) / parent.width * 0.7)) }
                            onPressed: m => poe(m.x)
                            onPositionChanged: m => poe(m.x)
                        }
                    }
                    Text {
                        Layout.fillWidth: true; Layout.topMargin: 12
                        text: "Arraste o quadro para mover e os cantos para ajustar. A roda do mouse aproxima.\n\nO original não muda: o recorte vira um arquivo novo."
                        color: Tema.cinza; wrapMode: Text.WordWrap
                        font { family: Tema.fonte; pixelSize: 11 }
                    }
                    Item { Layout.fillHeight: true }
                    Botao { Layout.fillWidth: true; texto: "desfazer tudo"; onClicado: raiz.limpa() }
                }
            }

            // ---- rodape ----
            Item {
                id: rodape
                anchors { left: raiz.editando ? parent.left : lado.right; right: parent.right; bottom: parent.bottom; margins: 14 }
                height: 32
                Text {
                    anchors { left: parent.left; right: botoes.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    elide: Text.ElideMiddle
                    text: raiz.aviso !== "" ? raiz.aviso
                        : raiz.atual === "" ? "" : raiz.atual.split("/").pop() + "   " + fotos.get(lista.currentIndex).tamanho
                    color: raiz.aviso !== "" ? Tema.osso : Tema.cinza
                    font { family: Tema.fonte; pixelSize: 12 }
                }
                Row {
                    id: botoes
                    anchors.right: parent.right
                    spacing: 8
                    enabled: !raiz.ocupado
                    Botao { texto: raiz.editando ? "voltar  esc" : "recortar  e"; onClicado: raiz.editando ? raiz.editando = false : raiz.edita() }
                    Botao { texto: raiz.editando ? "salvar e usar  ⏎" : "usar  ⏎"; forte: true; onClicado: raiz.editando ? raiz.salva() : raiz.usa() }
                }
            }
        }
    }
}
