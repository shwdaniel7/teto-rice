//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris

// Player: toca o Spotify pelo Soloist e controla qualquer outro programa com musica (MPRIS). Abrir: teto-som
ShellRoot {
    id: raiz
    readonly property string casa: Quickshell.env("HOME")
    readonly property string som: Quickshell.env("TETO_SOM") || casa + "/.config/teto/bin/teto-som"
    readonly property var tocadores: (solo.conectado ? [solo] : []).concat(Mpris.players.values)
    property var escolhido: null
    readonly property var p: {
        const t = tocadores
        if (escolhido && t.indexOf(escolhido) >= 0) return escolhido
        return t.find(x => x.isPlaying) ?? t[0] ?? null
    }
    property bool logado: false
    property string modo: "playlists"   // playlists | curtidas | busca | playlist | album
    property var dentro: null           // playlist ou album aberto: { tipo, uid, nome, volta, indice }
    property var lembrado: ({})         // ultima busca, para voltar sem carregar de novo
    property string procurado: ""
    property int guardado: 0
    property string aviso: ""
    property var barras: []

    function tempo(s) { s = Math.max(0, Math.floor(s || 0)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0") }
    function carrega(m, extra) {
        modo = m; itens.clear(); aviso = "carregando..."
        busca.running = false; busca.command = [som, "lista", m].concat(extra ? [extra] : []); busca.running = true
    }
    function vaiAba(m) { dentro = null; guardado = 0; carrega(m, m === "busca" ? procurado : "") }
    function procura(q) { if (q.trim() !== "") { procurado = q.trim(); vaiAba("busca") } }
    function abre(x) {
        dentro = { tipo: x.tipo, uid: x.uid, nome: x.nome, volta: modo, indice: lista.currentIndex }
        guardado = 0; carrega(x.tipo, x.uid)
    }
    function volta() {
        const d = dentro; if (!d) return false
        dentro = null; itens.clear(); guardado = d.indice
        if (d.volta === "busca" && lembrado.q === procurado) { busca.running = false; modo = "busca"; mostra(lembrado.d) }
        else carrega(d.volta, d.volta === "busca" ? procurado : "")
        return true
    }

    function idDe(x) { return String(x.id ?? x.uri ?? "").split(":").pop().split("/").pop() }
    function poe(tipo, x, n) {
        if (!x || !x.name) return
        const quem = tipo === "playlist" ? (Array.isArray(x.owner) ? x.owner[0] : x.owner?.display_name ?? "") : (x.artists ?? []).map(a => a.name).join(", ")
        itens.append({ tipo: tipo, uid: idDe(x), nome: x.name, sub: String(quem ?? ""), n: n ?? 0, dur: x.duration?.secs ?? 0 })
    }
    function mostra(d) {
        const antes = itens.count > 0 ? lista.currentIndex : guardado
        itens.clear()
        if (modo === "busca") {
            lembrado = { q: procurado, d: d };
            (d.tracks ?? []).slice(0, 15).forEach(x => poe("track", x));
            (d.playlists ?? []).slice(0, 6).forEach(x => poe("playlist", x));
            (d.albums ?? []).slice(0, 6).forEach(x => poe("album", x))
        } else if (modo === "playlists") (Array.isArray(d) ? d : []).forEach(x => poe("playlist", x))
        else {
            const f = Array.isArray(d) ? d : d.tracks ?? [], total = f.reduce((s, x) => s + (x.duration?.secs ?? 0), 0)
            if (f.length > 0) itens.append({ tipo: "todas", uid: "", nome: "tocar tudo", sub: f.length + " músicas · " + (total >= 3600 ? Math.floor(total / 3600) + " h " : "") + Math.floor(total % 3600 / 60) + " min", n: 0, dur: 0 })
            f.forEach((x, i) => poe("track", x, i + 1))
        }
        lista.currentIndex = Math.max(0, Math.min(antes, itens.count - 1))
        lista.positionViewAtIndex(lista.currentIndex, ListView.Contain)
        aviso = itens.count === 0 ? "nada por aqui" : ""
    }
    function toca(alvo, faixa, nome) {
        aviso = "abrindo " + nome + "..."
        comando.running = false; comando.command = [som, "toca", alvo].concat(faixa ? [faixa] : []); comando.running = true
        escolhido = solo
    }
    // Enter ou clique: playlist abre, musica toca dali em diante. "direto" toca a playlist sem abrir
    function usa(i, direto) {
        if (i < 0 || i >= itens.count) return
        const x = itens.get(i)
        const alvo = dentro ? "spotify:" + dentro.tipo + ":" + dentro.uid : modo === "curtidas" ? "curtidas" : ""
        if (x.tipo === "todas") toca(alvo, "", dentro ? dentro.nome : "curtidas")
        else if (x.tipo === "track") alvo ? toca(alvo, x.uid, x.nome) : toca("spotify:track:" + x.uid, "", x.nome)
        else if (direto) toca("spotify:" + x.tipo + ":" + x.uid, "", x.nome)
        else abre({ tipo: x.tipo, uid: x.uid, nome: x.nome })
    }
    // o Soloist recebe comandos; os outros tocadores, propriedades MPRIS
    function vaiPara(s) { if (p === solo) solo.cmd("seek", Math.round(s * 1000)); else p.position = s }
    function embaralha() { if (p === solo) solo.cmd("shuffle", solo.shuffle ? "off" : "on"); else if (p?.shuffleSupported) p.shuffle = !p.shuffle }
    function repete() {
        const n = p.loopState === MprisLoopState.None ? MprisLoopState.Playlist : p.loopState === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None
        if (p === solo) solo.cmd("repeat", n === MprisLoopState.Track ? "track" : n === MprisLoopState.Playlist ? "context" : "off"); else p.loopState = n
    }
    function volume(v) {
        if (!p) return
        v = Math.max(0, Math.min(1, v))
        if (p === solo) { solo.volume = v; mandaVolume.restart() } else if (p.volumeSupported) p.volume = v
    }
    Timer { id: mandaVolume; interval: 120; onTriggered: solo.cmd("volume", Math.round(solo.volume * 100)) } // junta os giros da roda num comando so

    // Spotify (Soloist): mesmos nomes de um tocador MPRIS, alimentado pelos eventos do proprio Soloist
    QtObject {
        id: solo
        readonly property string dbusName: "soloist"
        readonly property string identity: "spotify"
        property bool conectado: false
        property bool aqui: false
        property string estado: "idle"
        property string trackUri: ""
        property string trackTitle: ""
        property string trackArtist: ""
        property string trackAlbum: ""
        property string trackArtUrl: ""
        property string de: ""
        property var fila: []
        property real volume: 0
        property real length: 0
        property real position: 0
        property var ancora: ({ position_ms: 0, timestamp_ms: 0, speed: 0 })
        property bool shuffle: false
        property int loopState: MprisLoopState.None
        readonly property bool isPlaying: aqui && (estado === "playing" || estado === "buffering")
        readonly property bool canGoNext: aqui
        readonly property bool canGoPrevious: aqui
        readonly property bool canSeek: aqui
        readonly property bool shuffleSupported: true
        readonly property bool loopSupported: true
        readonly property bool volumeSupported: true
        function cmd(...a) { Quickshell.execDetached([raiz.som, "cmd"].concat(a.map(String))) }
        function next() { cmd("next") }
        function previous() { cmd("prev") }
        function togglePlaying() { cmd(isPlaying ? "pause" : "play") }
        function atualiza() { position = Math.min(length || 1e9, Math.max(0, (ancora.position_ms + (ancora.speed ? (Date.now() - ancora.timestamp_ms) * ancora.speed : 0)) / 1000)) }
        function nome(e) { return e?.decorations?.identity?.name ?? "" }
        function artistas(e) { return (e?.decorations?.creators ?? []).map(c => nome(c.entity)).filter(x => x).join(", ") }
        function evento(e) {
            if (e.is_active !== undefined) aqui = e.is_active
            if (e.logged_in === false) aqui = false
            if (e.status) estado = e.status
            if (e.item?.uri) {
                const d = e.item.decorations ?? {}, capas = d.visual_identity?.cover ?? []
                trackUri = e.item.uri; trackTitle = nome(e.item); trackAlbum = nome(d.parent?.entity); trackArtist = artistas(e.item)
                trackArtUrl = (capas.find(c => c.size === "large") ?? capas[0])?.url ?? ""
                length = (d.playback?.duration_ms ?? 0) / 1000
            }
            if (e.type === "playback_state" || e.type === "context_changed") de = nome(e.context)
            if (e.type === "queue_changed") fila = (e.upcoming ?? []).filter(x => x.item?.uri).slice(0, 8).map(x => ({ nome: nome(x.item), quem: artistas(x.item) }))
            if (e.volume !== undefined && !mandaVolume.running) volume = e.volume / 100
            if (e.position) ancora = e.position
            if (e.options) {
                shuffle = e.options.shuffle ?? shuffle
                loopState = e.options.repeat === "track" ? MprisLoopState.Track : e.options.repeat === "context" ? MprisLoopState.Playlist : MprisLoopState.None
            }
            atualiza()
        }
    }
    Process {
        id: eventos
        command: [raiz.som, "segue"]
        stdout: SplitParser { onRead: l => { try { solo.evento(JSON.parse(l.slice(l.indexOf(" ") + 1))); solo.conectado = true } catch (e) { console.warn(e) } } }
        onExited: { solo.conectado = false; solo.aqui = false }
    }

    ListModel { id: itens }

    Process { // liga o Spotify de fundo; saida 2 = falta login
        running: true
        command: [raiz.som, "tocador"]
        onExited: c => { raiz.logado = c !== 2; if (raiz.logado) { eventos.running = true; raiz.vaiAba("playlists") } }
    }
    Process {
        id: busca
        stdout: SplitParser { onRead: l => { try { raiz.mostra(JSON.parse(l)) } catch (e) { console.warn(e) } } } // primeiro a lista guardada, depois a nova
        onExited: c => { if (c === 1 && itens.count === 0) raiz.aviso = "o Spotify nao respondeu" }
    }
    Process {
        id: comando
        onExited: c => { eventos.running = true; raiz.aviso = c === 0 ? "" : c === 3 ? "Spotify ocupado: tocando so essa e parecidas" : "nao tocou, tente de novo"; limpa.restart() }
    }
    Timer { id: limpa; interval: 4000; onTriggered: if (itens.count > 0 && !comando.running) raiz.aviso = "" }
    Process { // visualizador: so roda com o player aberto e musica tocando
        running: raiz.p !== null && raiz.p.isPlaying
        command: ["cava", "-p", raiz.casa + "/.config/teto/shell/cava.conf"]
        stdout: SplitParser { onRead: l => raiz.barras = l.split(";").slice(0, 48).map(Number) }
        onRunningChanged: if (!running) raiz.barras = []
    }
    Timer { running: raiz.p !== null && raiz.p.isPlaying; interval: 1000; repeat: true; onTriggered: raiz.p === solo ? solo.atualiza() : raiz.p.positionChanged() }

    PanelWindow {
        id: janela
        anchors { top: true; bottom: true; left: true; right: true }
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "teto-player"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: "transparent"
        MouseArea { anchors.fill: parent; onClicked: Qt.quit() }

        Rectangle {
            id: caixa
            width: 980; height: 560
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 14 }
            color: Tema.tinta
            border { width: 2; color: Tema.teto }
            focus: true
            NumberAnimation on anchors.topMargin { from: -40; to: 14; duration: 140; easing.type: Easing.OutQuad }
            NumberAnimation on opacity { from: 0; to: 1; duration: 120 }
            MouseArea { anchors.fill: parent; onClicked: caixa.forceActiveFocus() }
            Keys.onPressed: e => {
                e.accepted = true
                if (e.key === Qt.Key_Escape) { if (!raiz.volta()) Qt.quit() }
                else if (e.key === Qt.Key_Backspace || e.key === Qt.Key_Left || e.key === Qt.Key_H) raiz.volta()
                else if (e.key === Qt.Key_Space) raiz.p?.togglePlaying()
                else if (e.key === Qt.Key_Slash) campo.forceActiveFocus()
                else if (e.key === Qt.Key_Down || e.key === Qt.Key_J) lista.incrementCurrentIndex()
                else if (e.key === Qt.Key_Up || e.key === Qt.Key_K) lista.decrementCurrentIndex()
                else if (e.key === Qt.Key_PageDown) lista.currentIndex = Math.min(itens.count - 1, lista.currentIndex + 10)
                else if (e.key === Qt.Key_PageUp) lista.currentIndex = Math.max(0, lista.currentIndex - 10)
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) raiz.usa(lista.currentIndex, e.modifiers & Qt.ShiftModifier)
                else if (e.key === Qt.Key_Right || e.key === Qt.Key_L) { const x = itens.count > 0 ? itens.get(lista.currentIndex) : null; if (x && (x.tipo === "playlist" || x.tipo === "album")) raiz.usa(lista.currentIndex, false) }
                else if (e.key === Qt.Key_Tab) raiz.vaiAba(raiz.modo === "playlists" ? "curtidas" : "playlists")
                else if (e.key === Qt.Key_N && raiz.p?.canGoNext) raiz.p.next()
                else if (e.key === Qt.Key_B && raiz.p?.canGoPrevious) raiz.p.previous()
                else if (e.key === Qt.Key_S) raiz.embaralha()
                else if (e.key === Qt.Key_R && raiz.p?.loopSupported) raiz.repete()
                else if (e.key === Qt.Key_Plus || e.key === Qt.Key_Equal) raiz.volume(raiz.p.volume + 0.05)
                else if (e.key === Qt.Key_Minus) raiz.volume(raiz.p.volume - 0.05)
                else e.accepted = false
            }

            component Letra: Text { color: Tema.osso; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: Tema.fonte; pixelSize: 12 } }

            // ---- biblioteca ----
            Item {
                id: lado
                anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 2 }
                width: 430
                Rectangle {
                    x: 12; y: 12; width: parent.width - 24; height: 30
                    color: Tema.fundo; border { width: 1; color: campo.activeFocus ? Tema.teto : Tema.linha }
                    visible: raiz.logado
                    TextInput {
                        id: campo
                        anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                        verticalAlignment: TextInput.AlignVCenter
                        color: Tema.osso; selectionColor: Tema.teto; clip: true
                        font { family: Tema.fonte; pixelSize: 12 }
                        onAccepted: { raiz.procura(text); caixa.forceActiveFocus() }
                        Keys.onEscapePressed: caixa.forceActiveFocus()
                    }
                    Letra { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "buscar músicas, playlists e álbuns  /"; color: Tema.cinza; visible: campo.text === "" }
                }
                Row {
                    x: 12; y: 50; spacing: 6
                    visible: raiz.logado && !raiz.dentro
                    Botao { implicitHeight: 26; tamanho: 11; texto: "playlists"; ativo: raiz.modo === "playlists"; onClicado: raiz.vaiAba("playlists") }
                    Botao { implicitHeight: 26; tamanho: 11; texto: "curtidas"; ativo: raiz.modo === "curtidas"; onClicado: raiz.vaiAba("curtidas") }
                    Botao { implicitHeight: 26; tamanho: 11; texto: "busca"; ativo: raiz.modo === "busca"; visible: raiz.procurado !== ""; onClicado: raiz.vaiAba("busca") }
                }
                Row { // dentro de uma playlist
                    x: 12; y: 50; spacing: 10
                    visible: raiz.logado && raiz.dentro !== null
                    Botao { id: bvolta; implicitHeight: 26; tamanho: 11; texto: "󰁍 voltar"; onClicado: raiz.volta() }
                    Letra { anchors.verticalCenter: parent.verticalCenter; width: lado.width - bvolta.width - 40; text: raiz.dentro?.nome ?? ""; color: Tema.teto; font { pixelSize: 14; weight: 800 } }
                }
                ListView {
                    id: lista
                    anchors { fill: parent; topMargin: 86; bottomMargin: 6 }
                    clip: true; model: itens; highlightMoveDuration: 80; boundsBehavior: Flickable.StopAtBounds
                    delegate: Rectangle {
                        id: linha
                        required property int index
                        required property string uid
                        required property string nome
                        required property string sub
                        required property string tipo
                        required property int n
                        required property int dur
                        readonly property bool faixa: tipo === "track"
                        readonly property bool pasta: tipo === "playlist" || tipo === "album"
                        readonly property bool tocando: solo.aqui && (faixa ? solo.trackUri === "spotify:track:" + uid || (solo.trackTitle === nome && solo.trackArtist === sub) : pasta && solo.de === nome)
                        width: lista.width; height: 40
                        color: ListView.isCurrentItem ? Tema.linha : mi.containsMouse ? "#1a1922" : "transparent"
                        MouseArea { id: mi; anchors.fill: parent; hoverEnabled: true; onClicked: { lista.currentIndex = linha.index; raiz.usa(linha.index, false) } }
                        Rectangle { width: 3; height: parent.height; color: Tema.teto; visible: linha.ListView.isCurrentItem }
                        Letra {
                            x: 10; width: 28; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter
                            text: linha.tocando ? "♪" : linha.tipo === "todas" ? "󰐊" : linha.pasta ? (linha.tipo === "album" ? "󰀥" : "󰲸") : linha.n > 0 ? linha.n : "♪"
                            color: linha.tocando || linha.tipo === "todas" ? Tema.teto : Tema.cinza
                            font.pixelSize: linha.pasta || linha.tipo === "todas" ? 15 : 11
                        }
                        Letra { x: 50; y: 5; width: direita.x - 58; text: linha.nome; color: linha.tocando ? Tema.teto : Tema.osso; font.weight: 700 }
                        Letra { x: 50; y: 21; width: direita.x - 58; text: (raiz.modo === "busca" && linha.pasta ? (linha.tipo === "album" ? "álbum · " : "playlist · ") : "") + linha.sub; color: Tema.cinza; font.pixelSize: 10 }
                        Item {
                            id: direita
                            anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                            width: 34; height: 26
                            Letra { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: linha.dur > 0 ? raiz.tempo(linha.dur) : linha.pasta && !mi.containsMouse && !bt.containsMouse ? "󰅂" : ""; color: Tema.cinza; font.pixelSize: linha.pasta ? 15 : 11 }
                            Rectangle { // tocar a playlist sem abrir
                                anchors.fill: parent; visible: linha.pasta && (mi.containsMouse || bt.containsMouse)
                                color: bt.containsMouse ? "#ee5a50" : Tema.teto
                                Letra { anchors.centerIn: parent; text: "󰐊"; color: Tema.tinta; font.pixelSize: 15 }
                                MouseArea { id: bt; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: raiz.usa(linha.index, true) }
                            }
                        }
                    }
                    Rectangle { // onde estou na lista
                        anchors.right: parent.right; width: 3; color: Tema.cinza; opacity: 0.6
                        visible: lista.contentHeight > lista.height
                        height: Math.max(20, lista.height * lista.visibleArea.heightRatio); y: lista.visibleArea.yPosition * lista.height
                    }
                }
                Letra { anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 280 } width: parent.width - 30; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; text: raiz.aviso; color: Tema.cinza; visible: raiz.logado && itens.count === 0 }
                Column {
                    anchors.centerIn: parent; spacing: 14
                    visible: !raiz.logado
                    Letra { anchors.horizontalCenter: parent.horizontalCenter; text: "Spotify ainda sem login"; color: Tema.cinza }
                    Botao {
                        anchors.horizontalCenter: parent.horizontalCenter
                        texto: "entrar no Spotify"; forte: true
                        onClicado: { Quickshell.execDetached(["kitty", "--hold", "--class", "teto-login", raiz.som, "entrar"]); Qt.quit() }
                    }
                }
            }
            Rectangle { id: risco; anchors { left: lado.right; top: parent.top; bottom: parent.bottom; margins: 2 } width: 1; color: Tema.linha }

            // ---- tocando agora ----
            Item {
                id: agora
                anchors { left: risco.right; right: parent.right; top: parent.top; bottom: parent.bottom; margins: 20 }
                Rectangle {
                    id: capa
                    width: 180; height: 180; color: Tema.fundo; border { width: 1; color: Tema.linha }
                    Image { // sem capa: a Teto
                        anchors.centerIn: parent
                        width: 116; height: 124; smooth: false
                        visible: arte.status !== Image.Ready
                        source: "file://" + raiz.casa + "/.config/teto/sprites/" + (raiz.p?.isPlaying ? "happy" : "sleep") + ".png"
                    }
                    Image { id: arte; anchors { fill: parent; margins: 1 } source: raiz.p?.trackArtUrl ?? ""; sourceSize: Qt.size(360, 360); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                }
                Column {
                    anchors { left: capa.right; leftMargin: 18; right: parent.right; top: parent.top }
                    spacing: 6
                    Letra { width: parent.width; text: raiz.p?.trackTitle || "nada tocando"; font { pixelSize: 18; weight: 800 } maximumLineCount: 3; wrapMode: Text.Wrap }
                    Letra { width: parent.width; text: raiz.p?.trackArtist ?? ""; color: Tema.teto; font { pixelSize: 13; weight: 700 } maximumLineCount: 2; wrapMode: Text.Wrap }
                    Letra { width: parent.width; text: raiz.p?.trackAlbum ?? ""; color: Tema.cinza }
                    Letra { width: parent.width; text: raiz.p === solo && solo.de !== "" ? "󰲸 " + solo.de : ""; color: Tema.cinza; font.pixelSize: 11 }
                }
                Column { // a seguir
                    anchors { left: parent.left; right: parent.right; top: capa.bottom; topMargin: 16 }
                    spacing: 5
                    visible: raiz.p === solo && solo.fila.length > 0
                    Letra { text: "a seguir"; color: Tema.teto; font { pixelSize: 11; weight: 700 } }
                    Repeater {
                        model: solo.fila
                        Item {
                            required property var modelData
                            required property int index
                            width: parent.width; height: 16
                            Letra { width: 16; text: parent.index + 1; color: Tema.cinza; font.pixelSize: 11 }
                            Letra { id: nf; x: 20; width: Math.min(implicitWidth, parent.width * 0.6); text: parent.modelData.nome; font.pixelSize: 11 }
                            Letra { anchors { left: nf.right; leftMargin: 8; right: parent.right } text: parent.modelData.quem; color: Tema.cinza; font.pixelSize: 11 }
                        }
                    }
                }
                Row { // visualizador
                    id: onda
                    anchors { left: parent.left; right: parent.right; bottom: trilho.top; bottomMargin: 3 }
                    height: 66; spacing: 2
                    Repeater {
                        model: 48
                        Rectangle {
                            required property int index
                            anchors.bottom: parent.bottom
                            width: (onda.width - 94) / 48
                            height: Math.max(1, (raiz.barras[index] || 0) / 100 * onda.height)
                            color: (index + 0.5) / 48 <= trilho.fracao ? Tema.teto : "#5a1a20"
                        }
                    }
                }
                Rectangle {
                    id: trilho
                    readonly property real fracao: raiz.p && raiz.p.length > 0 ? Math.min(1, raiz.p.position / raiz.p.length) : 0
                    anchors { left: parent.left; right: parent.right; bottom: tempos.top; bottomMargin: 7 }
                    height: 4; color: Tema.linha
                    Rectangle { width: parent.width * trilho.fracao; height: parent.height; color: Tema.teto }
                    Rectangle { x: parent.width * trilho.fracao - 4; y: -3; width: 8; height: 10; color: Tema.osso; visible: raiz.p !== null }
                    MouseArea { anchors { fill: parent; margins: -8 } cursorShape: Qt.PointingHandCursor; onClicked: m => { if (raiz.p?.canSeek) raiz.vaiPara(Math.max(0, Math.min(1, (m.x - 8) / trilho.width)) * raiz.p.length) } }
                }
                Mascote {
                    visible: raiz.p !== null
                    x: Math.max(0, Math.min(parent.width - width, trilho.width * trilho.fracao - width / 2))
                    y: trilho.y - height + 5
                    tocando: raiz.p?.isPlaying ?? false; barras: raiz.barras; musica: raiz.p?.trackTitle ?? ""
                }
                Item {
                    id: tempos
                    anchors { left: parent.left; right: parent.right; bottom: botoes.top; bottomMargin: 6 }
                    height: 16
                    Letra { text: raiz.tempo(raiz.p?.position); color: Tema.cinza; font.pixelSize: 11 }
                    Letra { anchors.horizontalCenter: parent.horizontalCenter; width: parent.width - 100; horizontalAlignment: Text.AlignHCenter; text: itens.count > 0 ? raiz.aviso : ""; color: Tema.cinza; font.pixelSize: 11 }
                    Letra { anchors.right: parent.right; text: raiz.tempo(raiz.p?.length); color: Tema.cinza; font.pixelSize: 11 }
                }
                Row {
                    id: botoes
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
                    spacing: 8
                    enabled: raiz.p !== null
                    Botao { texto: "󰒟"; tamanho: 16; visible: raiz.p?.shuffleSupported ?? false; ativo: raiz.p?.shuffle ?? false; onClicado: raiz.embaralha() }
                    Botao { texto: "󰒮"; tamanho: 18; enabled: raiz.p?.canGoPrevious ?? false; onClicado: raiz.p.previous() }
                    Botao { texto: raiz.p?.isPlaying ? "󰏤" : "󰐊"; tamanho: 20; forte: true; implicitWidth: 64; onClicado: raiz.p.togglePlaying() }
                    Botao { texto: "󰒭"; tamanho: 18; enabled: raiz.p?.canGoNext ?? false; onClicado: raiz.p.next() }
                    Botao {
                        texto: raiz.p?.loopState === MprisLoopState.Track ? "󰑘" : "󰑖"; tamanho: 16
                        visible: raiz.p?.loopSupported ?? false; ativo: (raiz.p?.loopState ?? 0) !== MprisLoopState.None
                        onClicado: raiz.repete()
                    }
                }
                Letra { // de onde vem o som; clique troca
                    anchors { left: parent.left; bottom: parent.bottom; bottomMargin: 8 }
                    text: (raiz.p?.identity ?? "").toLowerCase().slice(0, 14) + (raiz.tocadores.length > 1 ? " ⇄" : "")
                    color: Tema.cinza; font.pixelSize: 10
                    MouseArea { anchors { fill: parent; margins: -6 } onClicked: { const t = raiz.tocadores; if (t.length > 1) raiz.escolhido = t[(t.indexOf(raiz.p) + 1) % t.length] } }
                }
                Row { // volume: clique ou roda do mouse
                    anchors { right: parent.right; bottom: parent.bottom; bottomMargin: 7 }
                    spacing: 8
                    visible: raiz.p?.volumeSupported ?? false
                    Letra { text: "󰕾"; color: Tema.cinza; font.pixelSize: 13 }
                    Rectangle {
                        id: vol
                        anchors.verticalCenter: parent.verticalCenter
                        width: 70; height: 4; color: Tema.linha
                        Rectangle { width: parent.width * Math.min(1, raiz.p?.volume ?? 0); height: parent.height; color: Tema.teto }
                        MouseArea {
                            anchors { fill: parent; margins: -9 }
                            cursorShape: Qt.PointingHandCursor
                            onPressed: m => raiz.volume((m.x - 9) / vol.width)
                            onPositionChanged: m => raiz.volume((m.x - 9) / vol.width)
                            onWheel: w => raiz.volume(raiz.p.volume + (w.angleDelta.y > 0 ? 0.05 : -0.05))
                        }
                    }
                }
            }
        }
    }
}
