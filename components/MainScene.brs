sub init()
    m.menu = m.top.findNode("menu")
    m.lista = m.top.findNode("lista")
    m.encabezado = m.top.findNode("encabezadoLista")
    m.video = m.top.findNode("video")
    m.avisoGrupo = m.top.findNode("avisoGrupo")
    m.aviso = m.top.findNode("aviso")
    m.avisoTimer = m.top.findNode("avisoTimer")
    m.avisoTimer.observeField("fire", "alAvisoTimer")
    m.radioGrupo = m.top.findNode("radioGrupo")
    m.radioLogo = m.top.findNode("radioLogo")
    m.radioIcono = m.top.findNode("radioIcono")
    m.radioNombre = m.top.findNode("radioNombre")
    m.radioEstado = m.top.findNode("radioEstado")
    m.estado = m.top.findNode("estado")
    m.zapTimer = m.top.findNode("zapTimer")
    m.zapTimer.observeField("fire", "alZapTimer")
    m.zapDestino = -1
    m.porZap = false
    m.recientePendiente = invalid
    m.previewFondo = m.top.findNode("previewFondo")
    m.previewGrupo = m.top.findNode("previewGrupo")
    m.previewIcono = m.top.findNode("previewIcono")
    m.previewLogo = m.top.findNode("previewLogo")
    m.previewNombre = m.top.findNode("previewNombre")
    m.previewEstado = m.top.findNode("previewEstado")
    m.buscador = m.top.findNode("buscador")
    m.animNubes = m.top.findNode("animNubes")
    m.animNubes.control = "start"
    m.buscadorBorde = m.top.findNode("buscadorBorde")
    m.buscadorTexto = m.top.findNode("buscadorTexto")
    m.focoAntesBuscar = invalid
    m.ultimaM3U = []
    m.origenSelector = ""
    m.autoInicio = false
    m.autoIntentos = 0
    m.enPreview = false
    m.completo = false
    m.previewValido = false

    m.guardada = cargarGuardada()
    m.listasM3U = cargarListasM3U()
    m.favoritos = leerRegistro("favoritos")
    m.recientes = leerRegistro("recientes")
    m.fuente = "otro"
    m.todos = []
    m.categorias = []
    m.enCategoria = false
    m.tituloBase = ""
    m.itemAccion = invalid
    m.accionesIds = []
    m.urlPendiente = ""
    m.completa = []      ' lista completa cargada
    m.actual = []        ' lista mostrada (tras filtrar)
    m.modoLista = "items"
    m.tituloLista = ""
    m.origenPreset = false
    m.nombrePreset = ""
    m.modoDialogo = "url"
    m.pendientes = []

    m.menu.content = construirMenu()
    m.menu.observeField("itemSelected", "alMenu")
    m.lista.observeField("itemSelected", "alElegirItem")
    m.lista.observeField("itemFocused", "alFocoLista")
    m.video.observeField("state", "alEstadoVideo")
    m.video.observeField("contentIndex", "alCambioIndice")

    m.menu.setFocus(true)

    m.enPreview = true
    m.completo = false
    geometriaVideo(false)

    m.autoInicio = true
    m.nombrePreset = "IPTV-ORG (espanol)"
    cargarM3U("https://iptv-org.github.io/iptv/languages/spa.m3u")
end sub

' ------------------------- Menu -------------------------

function construirMenu() as object
    raiz = CreateObject("roSGNode", "ContentNode")
    opciones = ["TV por pais", "TV por categoria", "TV y radio en vivo", "Favoritos", "Recientes", "Abrir URL...", "Cargar lista M3U...", "Videos de muestra", "Mi lista", "Borrar mi lista"]
    for each o in opciones
        raiz.createChild("ContentNode").title = o
    end for
    return raiz
end function

sub alMenu()
    i = m.menu.itemSelected
    m.estado.text = ""
    m.origenPreset = false
    m.origenSelector = ""
    m.autoInicio = false
    if i = 0 then
        mostrarSelector("paises")
    else if i = 1 then
        mostrarSelector("catiptv")
    else if i = 2 then
        mostrarPresets()
    else if i = 3 then
        abrirItems(m.favoritos, "Favoritos", "favoritos")
    else if i = 4 then
        abrirItems(m.recientes, "Recientes", "recientes")
    else if i = 5 then
        pedirTexto("url")
    else if i = 6 then
        pedirTexto("m3u")
    else if i = 7 then
        abrirItems(muestras(), "Videos de muestra")
    else if i = 8 then
        abrirItems(m.guardada, "Mi lista")
    else if i = 9 then
        m.guardada = []
        guardar()
        m.estado.text = "Mi lista borrada"
    end if
end sub

' ------------------------- Listas en vivo (presets) -------------------------

function presets() as object
    return [
        { titulo: "Telechancho Infinity", url: "https://telechancho.github.io/telechancho-iptv/telechancho-infinity.m3u" },
        { titulo: "M3U.CL Argentina", url: "https://www.m3u.cl/lista/AR.m3u" },
        { titulo: "M3U.CL Bolivia", url: "https://www.m3u.cl/lista/BO.m3u" },
        { titulo: "M3U.CL Brasil", url: "https://www.m3u.cl/lista/BR.m3u" },
        { titulo: "M3U.CL Chile", url: "https://www.m3u.cl/lista/CL.m3u" },
        { titulo: "M3U.CL Colombia", url: "https://www.m3u.cl/lista/CO.m3u" },
        { titulo: "M3U.CL Ecuador", url: "https://www.m3u.cl/lista/EC.m3u" },
        { titulo: "M3U.CL Espana", url: "https://www.m3u.cl/lista/ES.m3u" },
        { titulo: "M3U.CL Mexico", url: "https://www.m3u.cl/lista/MX.m3u" },
        { titulo: "M3U.CL Paraguay", url: "https://www.m3u.cl/lista/PY.m3u" },
        { titulo: "M3U.CL Peru", url: "https://www.m3u.cl/lista/PE.m3u" },
        { titulo: "M3U.CL Republica Dominicana", url: "https://www.m3u.cl/lista/DO.m3u" },
        { titulo: "M3U.CL Venezuela", url: "https://www.m3u.cl/lista/VE.m3u" },
        { titulo: "M3U.CL Musica", url: "https://www.m3u.cl/lista/musica.m3u" },
        { titulo: "M3U.CL Religiosos", url: "https://www.m3u.cl/lista/religiosos.m3u" },
        { titulo: "M3U.CL Total", url: "https://www.m3u.cl/lista/total.m3u" },
        { titulo: "IPTV-ORG (espanol)", url: "https://iptv-org.github.io/iptv/languages/spa.m3u" },
        { titulo: "TDTChannels TV", url: "https://www.tdtchannels.com/lists/tv.m3u8" },
        { titulo: "TDTChannels TV (M3U8+MPD)", url: "https://www.tdtchannels.com/lists/tv_mpd.m3u8" },
        { titulo: "TDTChannels Radio", url: "https://www.tdtchannels.com/lists/radio.m3u8" },
        { titulo: "TDTChannels TV+Radio", url: "https://www.tdtchannels.com/lists/tvradio.m3u8" },
        { titulo: "TDTChannels TV+Radio (M3U8+MPD)", url: "https://www.tdtchannels.com/lists/tvradio_mpd.m3u8" }
    ]
end function

sub mostrarPresets()
    m.modoLista = "presets"
    raiz = CreateObject("roSGNode", "ContentNode")
    for each p in listaPresets()
        raiz.createChild("ContentNode").title = p.titulo
    end for
    m.lista.content = raiz
    m.encabezado.text = "Television y radio en vivo"
    m.encabezado.visible = true
    m.lista.visible = true
    m.lista.setFocus(true)
    m.estado.text = "Elige una lista. Con * borras las que guardaste ([Mia])"
end sub

' ------------------------- Lista de elementos -------------------------

sub abrirItems(items as object, titulo as string, fuente = "otro" as string)
    m.fuente = fuente
    m.todos = items
    m.tituloBase = titulo
    m.enCategoria = false
    m.completa = items
    m.actual = items
    mostrarItems(titulo)
end sub

sub mostrarItems(titulo as string)
    m.modoLista = "items"
    m.tituloLista = titulo
    total = m.actual.Count()

    m.previewValido = false

    if total = 0 then
        m.lista.visible = false
        m.encabezado.visible = false
        m.estado.text = "La lista esta vacia"
        m.menu.setFocus(true)
        return
    end if

    limite = 2000
    raiz = CreateObject("roSGNode", "ContentNode")
    n = 0
    for each e in m.actual
        if n >= limite then exit for
        raiz.createChild("ContentNode").title = e.titulo
        n = n + 1
    end for

    m.lista.content = raiz
    m.encabezado.text = titulo + " (" + total.ToStr() + ")"
    m.encabezado.visible = true
    m.lista.visible = true
    m.lista.setFocus(true)

    if total > limite then
        m.estado.text = "Mostrando los primeros 2000. Presiona * para opciones (filtrar, favoritos)"
    else
        m.estado.text = "Presiona * para opciones (filtrar, favoritos)"
    end if
end sub

sub alElegirItem()
    idx = m.lista.itemSelected
    if m.modoLista = "presets" then
        p = listaPresets()[idx]
        m.origenPreset = true
        m.origenSelector = ""
        m.nombrePreset = p.titulo
        cargarM3U(p.url)
    else if m.modoLista = "paises" or m.modoLista = "catiptv" then
        elegirSelector(m.modoLista, idx)
    else if m.modoLista = "categorias" then
        alElegirCategoria(idx)
    else
        m.autoIntentos = 0
        if m.enPreview and m.previewValido and indiceActual() = idx and m.video.state <> "error" then
            irCompleto()
            return
        end if
        iniciarPreview(idx)
    end if
end sub

sub iniciarPreview(idx as integer)
    if not m.enPreview then
        m.enPreview = true
        panelPreview(true)
    end if
    m.completo = false
    geometriaVideo(false)
    m.previewValido = true
    if idx < 2000 then m.lista.jumpToItem = idx
    reproducir(m.actual, idx)
    m.estado.text = "OK otra vez: pantalla completa   |   Atras: detener vista previa"
end sub

function paisesIptv() as object
    return [
        { n: "Alemania", c: "de" }, { n: "Argentina", c: "ar" }, { n: "Bolivia", c: "bo" },
        { n: "Brasil", c: "br" }, { n: "Canada", c: "ca" }, { n: "Chile", c: "cl" },
        { n: "Colombia", c: "co" }, { n: "Costa Rica", c: "cr" }, { n: "Cuba", c: "cu" },
        { n: "Ecuador", c: "ec" }, { n: "El Salvador", c: "sv" }, { n: "Espana", c: "es" },
        { n: "Estados Unidos", c: "us" }, { n: "Francia", c: "fr" }, { n: "Guatemala", c: "gt" },
        { n: "Honduras", c: "hn" }, { n: "Italia", c: "it" }, { n: "Mexico", c: "mx" },
        { n: "Nicaragua", c: "ni" }, { n: "Panama", c: "pa" }, { n: "Paraguay", c: "py" },
        { n: "Peru", c: "pe" }, { n: "Portugal", c: "pt" }, { n: "Puerto Rico", c: "pr" },
        { n: "Reino Unido", c: "uk" }, { n: "Republica Dominicana", c: "do" },
        { n: "Uruguay", c: "uy" }, { n: "Venezuela", c: "ve" }
    ]
end function

function categoriasIptv() as object
    return [
        { n: "Aire libre", c: "outdoor" }, { n: "Animacion", c: "animation" }, { n: "Autos", c: "auto" },
        { n: "Ciencia", c: "science" }, { n: "Clasicos", c: "classic" }, { n: "Clima", c: "weather" },
        { n: "Cocina", c: "cooking" }, { n: "Comedia", c: "comedy" }, { n: "Compras", c: "shop" },
        { n: "Cultura", c: "culture" }, { n: "Deportes", c: "sports" }, { n: "Documentales", c: "documentary" },
        { n: "Educacion", c: "education" }, { n: "Entretenimiento", c: "entertainment" },
        { n: "Estilo de vida", c: "lifestyle" }, { n: "Familia", c: "family" }, { n: "General", c: "general" },
        { n: "Infantil", c: "kids" }, { n: "Legislativo", c: "legislative" }, { n: "Musica", c: "music" },
        { n: "Negocios", c: "business" }, { n: "Noticias", c: "news" }, { n: "Peliculas", c: "movies" },
        { n: "Relax", c: "relax" }, { n: "Religiosos", c: "religious" }, { n: "Series", c: "series" },
        { n: "Viajes", c: "travel" }
    ]
end function

function baseSelector(tipo as string) as string
    if tipo = "paises" then return "https://iptv-org.github.io/iptv/countries/"
    return "https://iptv-org.github.io/iptv/categories/"
end function

function opcionesSelector(tipo as string) as object
    if tipo = "paises" then return paisesIptv()
    return categoriasIptv()
end function

sub mostrarSelector(tipo as string)
    m.modoLista = tipo
    raiz = CreateObject("roSGNode", "ContentNode")
    for each o in opcionesSelector(tipo)
        raiz.createChild("ContentNode").title = o.n + "   (" + o.c + ")"
    end for
    m.lista.content = raiz
    if tipo = "paises" then
        m.encabezado.text = "TV por pais"
    else
        m.encabezado.text = "TV por categoria"
    end if
    m.encabezado.visible = true
    m.lista.visible = true
    sec = CreateObject("roRegistrySection", "OpenPlayer")
    sel = 0
    if sec.Exists("sel_" + tipo) then sel = sec.Read("sel_" + tipo).ToInt()
    if sel < 0 or sel >= raiz.getChildCount() then sel = 0
    m.lista.jumpToItem = sel
    m.lista.setFocus(true)
    alFocoLista()
end sub

sub alFocoLista()
    if m.modoLista <> "paises" and m.modoLista <> "catiptv" then return
    ops = opcionesSelector(m.modoLista)
    i = m.lista.itemFocused
    if i < 0 or i >= ops.Count() then return
    m.estado.text = baseSelector(m.modoLista) + ops[i].c + ".m3u"
end sub

sub elegirSelector(tipo as string, idx as integer)
    ops = opcionesSelector(tipo)
    if idx < 0 or idx >= ops.Count() then return
    sec = CreateObject("roRegistrySection", "OpenPlayer")
    sec.Write("sel_" + tipo, idx.ToStr())
    sec.Flush()
    m.origenPreset = false
    m.origenSelector = tipo
    m.nombrePreset = "IPTV-ORG " + ops[idx].n
    cargarM3U(baseSelector(tipo) + ops[idx].c + ".m3u")
end sub

sub geometriaVideo(completo as boolean)
    if completo then
        m.video.translation = [0, 0]
        m.video.width = 1280
        m.video.height = 720
        m.video.enableUI = true
        m.previewGrupo.visible = false
        m.animNubes.control = "pause"
    else
        m.video.translation = [820, 120]
        m.video.width = 420
        m.video.height = 236
        m.video.enableUI = false
        m.previewGrupo.visible = m.enPreview
        m.animNubes.control = "resume"
    end if
end sub

sub panelPreview(activo as boolean)
    m.previewFondo.visible = true
end sub

function itemActual() as object
    if m.ultimosItems = invalid then return invalid
    i = indiceActual()
    if i < 0 or i >= m.ultimosItems.Count() then return invalid
    return m.ultimosItems[i]
end function

sub actualizarInfoPreview(item as object)
    if item = invalid then return
    m.previewNombre.text = item.titulo
    radio = esRadio(item, formatoDe(item.url, ""))
    logo = campo(item, "logo")
    m.previewLogo.visible = radio and logo <> ""
    m.previewIcono.visible = radio and logo = ""
    if radio and logo <> "" then m.previewLogo.uri = logo
    m.previewEstado.text = "Cargando..."
end sub

function textoEstado(estado as string) as string
    if estado = "buffering" then return "Cargando..."
    if estado = "playing" then return "Reproduciendo"
    if estado = "paused" then return "En pausa"
    return ""
end function

sub irCompleto()
    m.completo = true
    geometriaVideo(true)
    m.video.setFocus(true)
    item = itemActual()
    if item <> invalid then
        actualizarPantallaRadio(item, esRadio(item, formatoDe(item.url, "")))
        t = textoEstado(m.video.state)
        if t <> "" then m.radioEstado.text = t
    end if
    if m.recientePendiente <> invalid and m.video.state = "playing" then
        registrarReciente(m.recientePendiente)
        m.recientePendiente = invalid
    end if
    mostrarAviso("Arriba/Abajo: cambiar canal   |   * favoritos   |   Atras: volver a la lista", 3)
end sub

sub volverAPreview()
    m.completo = false
    m.zapTimer.control = "stop"
    m.zapDestino = -1
    m.avisoTimer.control = "stop"
    m.avisoGrupo.visible = false
    m.radioGrupo.visible = false
    geometriaVideo(false)
    actualizarInfoPreview(itemActual())
    t = textoEstado(m.video.state)
    if t <> "" then m.previewEstado.text = t
    if m.ultimosItems <> invalid and m.actual <> invalid and m.lista.visible and m.modoLista = "items" and m.ultimosItems.Count() = m.actual.Count() then
        i = indiceActual()
        if i >= 0 and i < 2000 and i < m.actual.Count() then
            m.lista.jumpToItem = i
            m.previewValido = true
        end if
    end if
    m.estado.text = ""
    if m.lista.visible then
        m.lista.setFocus(true)
    else
        m.menu.setFocus(true)
    end if
end sub

sub detenerPreview()
    m.completo = false
    m.previewValido = false
    m.pendientes = []
    m.recientePendiente = invalid
    m.video.control = "stop"
    m.video.visible = false
    geometriaVideo(false)
    m.previewLogo.visible = false
    m.previewIcono.visible = false
    m.previewNombre.text = "Sin reproduccion"
    m.previewEstado.text = ""
end sub

sub enfocarBuscador()
    if m.lista.hasFocus() then
        m.focoAntesBuscar = m.lista
    else
        m.focoAntesBuscar = m.menu
    end if
    m.buscadorBorde.color = "0xFF8800FF"
    m.buscadorTexto.color = "0xFFFFFFFF"
    m.buscador.setFocus(true)
end sub

sub salirBuscador()
    m.buscadorBorde.color = "0x555555FF"
    m.buscadorTexto.color = "0xCCCCCCFF"
    if m.focoAntesBuscar <> invalid and m.focoAntesBuscar.visible then
        m.focoAntesBuscar.setFocus(true)
    else if m.lista.visible then
        m.lista.setFocus(true)
    else
        m.menu.setFocus(true)
    end if
end sub

sub buscarCanales(texto as string)
    q = LCase(texto)
    vistos = {}
    res = []
    for each fuente in [m.ultimaM3U, m.favoritos, m.recientes]
        if fuente <> invalid then
            for each e in fuente
                if Instr(1, LCase(e.titulo), q) > 0 and not vistos.DoesExist(e.url) then
                    vistos[e.url] = true
                    res.Push(e)
                end if
            end for
        end if
    end for
    salirBuscador()
    if res.Count() = 0 then
        m.buscadorTexto.text = "Buscar canal..."
        m.estado.text = "Sin resultados para " + texto
        return
    end if
    m.buscadorTexto.text = "Buscar: " + texto
    m.origenPreset = false
    m.origenSelector = ""
    abrirItems(res, "Busqueda: " + texto + " (" + res.Count().ToStr() + ")")
end sub

sub aplicarFiltro(texto as string)
    if texto = "" then
        m.actual = m.completa
    else
        q = LCase(texto)
        res = []
        for each e in m.completa
            if Instr(1, LCase(e.titulo), q) > 0 then res.Push(e)
        end for
        if res.Count() = 0 then
            m.estado.text = "Sin resultados para " + texto
            m.lista.setFocus(true)
            return
        end if
        m.actual = res
    end if
    mostrarItems(m.tituloLista)
end sub

function muestras() as object
    base = "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/"
    return [
        { titulo: "Big Buck Bunny (MP4)", url: base + "BigBuckBunny.mp4" },
        { titulo: "Sintel (MP4)", url: base + "Sintel.mp4" },
        { titulo: "Tears of Steel (MP4)", url: base + "TearsOfSteel.mp4" },
        { titulo: "Apple bipbop (HLS)", url: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8" }
    ]
end function

' ------------------------- Reproduccion -------------------------

' Formato para un elemento. Si no se reconoce por extension, se asume HLS
' y alEstadoVideo prueba otros formatos si falla (util para radios sin extension).
function formatoDe(url as string, forzado as string) as string
    if forzado <> "" then return forzado
    f = detectarFormato(url)
    if f = "" then return "hls"
    return f
end function

' Reproduce desde "inicio" (maximo 20 elementos seguidos).
sub reproducir(items as object, inicio as integer, forzado = "" as string, zap = false as boolean)
    m.ultimosItems = items
    m.ultimoInicio = inicio

    if forzado = "" then
        m.porZap = zap
        m.recientePendiente = items[inicio]
        m.pendientes = []
        if detectarFormato(items[inicio].url) = "" then m.pendientes = ["mp3", "aac", "mp4"]
    end if

    ultimo = inicio + 19
    if ultimo > items.Count() - 1 then ultimo = items.Count() - 1

    raiz = CreateObject("roSGNode", "ContentNode")
    for i = inicio to ultimo
        nodo = raiz.createChild("ContentNode")
        nodo.title = items[i].titulo
        nodo.url = items[i].url
        if i = inicio then
            nodo.streamFormat = formatoDe(items[i].url, forzado)
        else
            nodo.streamFormat = formatoDe(items[i].url, "")
        end if
    end for

    m.video.control = "stop"
    m.video.contentIsPlaylist = true
    m.video.content = raiz
    m.video.visible = true
    m.video.control = "play"

    if m.enPreview and not m.completo then
        m.radioGrupo.visible = false
        actualizarInfoPreview(items[inicio])
        m.lista.setFocus(true)
        return
    end if

    m.completo = true
    geometriaVideo(true)
    m.video.setFocus(true)
    actualizarPantallaRadio(items[inicio], esRadio(items[inicio], formatoDe(items[inicio].url, forzado)))

    if forzado = "" then
        if zap then
            texto = textoCanal(inicio)
            if not esFavorito(items[inicio].url) then texto = texto + "   (* favoritos)"
            mostrarAviso(texto, 3)
        else if not esFavorito(items[inicio].url) then
            mostrarAviso("Presiona * para agregar a favoritos", 3)
        end if
    end if
end sub

function indiceActual() as integer
    ci = m.video.contentIndex
    if ci < 0 then ci = 0
    return m.ultimoInicio + ci
end function

function textoCanal(i as integer) as string
    return (i + 1).ToStr() + "/" + m.ultimosItems.Count().ToStr() + "   " + m.ultimosItems[i].titulo
end function

sub zapear(delta as integer)
    if m.ultimosItems = invalid then return
    total = m.ultimosItems.Count()
    if total < 2 then return

    base = m.zapDestino
    if base < 0 then base = indiceActual()
    nuevo = base + delta
    if nuevo < 0 then nuevo = total - 1
    if nuevo >= total then nuevo = 0

    m.zapDestino = nuevo
    mostrarAviso(textoCanal(nuevo), 3)
    m.zapTimer.control = "stop"
    m.zapTimer.control = "start"
end sub

sub alZapTimer()
    if m.zapDestino < 0 or not m.video.visible then return
    destino = m.zapDestino
    m.zapDestino = -1
    reproducir(m.ultimosItems, destino, "", true)
end sub

sub alEstadoVideo()
    estado = m.video.state
    if estado = "playing" then m.autoIntentos = 0
    if estado = "playing" and m.completo and m.recientePendiente <> invalid then
        registrarReciente(m.recientePendiente)
        m.recientePendiente = invalid
    end if

    if estado = "error" then
        if m.pendientes.Count() > 0 then
            fmt = m.pendientes.Shift()
            reproducir(m.ultimosItems, m.ultimoInicio, fmt)
            return
        end if
        m.recientePendiente = invalid
        if m.enPreview and not m.completo then
            if m.autoIntentos > 0 then
                m.autoIntentos = m.autoIntentos - 1
                sig = indiceActual() + 1
                if sig < m.actual.Count() and sig < 2000 and m.ultimosItems.Count() = m.actual.Count() then
                    iniciarPreview(sig)
                    return
                end if
            end if
            m.previewEstado.text = "No disponible (error " + m.video.errorCode.ToStr() + ")"
            m.video.control = "stop"
            return
        end if
        if m.porZap then
            m.radioGrupo.visible = false
            mostrarAviso("No disponible (error " + m.video.errorCode.ToStr() + "). Arriba/Abajo para cambiar", 4)
            return
        end if
        m.estado.text = "Error " + m.video.errorCode.ToStr() + ": " + m.video.errorMsg
        cerrarVideo()
    else if estado = "finished" then
        if m.enPreview and not m.completo then
            m.previewEstado.text = "Finalizado"
        else
            cerrarVideo()
        end if
    else if m.enPreview and not m.completo then
        t = textoEstado(estado)
        if t <> "" then m.previewEstado.text = t
    else if m.radioGrupo.visible then
        if estado = "buffering" then
            m.radioEstado.text = "Cargando..."
        else if estado = "playing" then
            m.radioEstado.text = "Reproduciendo"
        else if estado = "paused" then
            m.radioEstado.text = "En pausa"
        end if
    end if
end sub

' Al pasar al siguiente elemento de la lista, actualiza la pantalla de radio
sub alCambioIndice()
    if m.ultimosItems = invalid or not m.video.visible then return
    idx = m.ultimoInicio + m.video.contentIndex
    if idx < 0 or idx >= m.ultimosItems.Count() then return
    item = m.ultimosItems[idx]
    if m.enPreview and not m.completo then
        actualizarInfoPreview(item)
    else
        actualizarPantallaRadio(item, esRadio(item, formatoDe(item.url, "")))
    end if
end sub

sub cerrarVideo()
    if m.completo then
        volverAPreview()
        return
    end if
    m.completo = false
    m.pendientes = []
    m.zapTimer.control = "stop"
    m.zapDestino = -1
    m.recientePendiente = invalid
    if m.ultimosItems <> invalid and m.lista.visible and m.modoLista = "items" and m.ultimosItems.Count() = m.actual.Count() then
        i = indiceActual()
        if i >= 0 and i < 2000 and i < m.actual.Count() then m.lista.jumpToItem = i
    end if
    m.avisoTimer.control = "stop"
    m.avisoGrupo.visible = false
    m.radioGrupo.visible = false
    m.video.control = "stop"
    m.video.visible = false
    if m.lista.visible then
        m.lista.setFocus(true)
    else
        m.menu.setFocus(true)
    end if
end sub

' ------------------------- Dialogo de texto -------------------------

sub pedirTexto(modo as string)
    m.modoDialogo = modo
    m.dlg = CreateObject("roSGNode", "StandardKeyboardDialog")
    m.dlg.text = "https://"
    if modo = "url" then
        m.dlg.title = "Abrir URL"
        m.dlg.message = ["Direccion del video o audio (mp4, mkv, m3u8, mpd, mp3...)"]
        m.dlg.buttons = ["Reproducir", "Guardar en Mi lista", "Cancelar"]
    else if modo = "m3u" then
        m.dlg.title = "Cargar lista M3U"
        m.dlg.message = ["Direccion de una lista .m3u o .m3u8"]
        m.dlg.buttons = ["Cargar", "Guardar lista", "Cancelar"]
    else if modo = "nombre" then
        m.dlg.title = "Nombre de la lista"
        m.dlg.message = ["Como quieres llamar a esta lista"]
        m.dlg.buttons = ["Guardar", "Cancelar"]
        m.dlg.text = nombreSugerido(m.urlPendiente)
    else if modo = "buscar" then
        m.dlg.title = "Buscar canal"
        m.dlg.message = ["Busca por nombre en la lista cargada, favoritos y recientes"]
        m.dlg.buttons = ["Buscar", "Cancelar"]
        m.dlg.text = ""
    else
        m.dlg.title = "Filtrar"
        m.dlg.message = ["Texto a buscar en los nombres"]
        m.dlg.buttons = ["Filtrar", "Quitar filtro", "Cancelar"]
        m.dlg.text = ""
    end if
    m.dlg.observeFieldScoped("buttonSelected", "alBotonDialogo")
    m.top.dialog = m.dlg
end sub

sub alBotonDialogo(evento as object)
    idx = evento.getData()

    if m.modoDialogo = "acciones" then
        m.dlg.close = true
        ejecutarAccion(idx)
        return
    end if

    texto = m.dlg.text.Trim()
    m.dlg.close = true

    if m.modoDialogo = "buscar" then
        if idx = 0 and texto <> "" then
            buscarCanales(texto)
        else
            salirBuscador()
        end if
        return
    end if

    if m.modoDialogo = "filtro" then
        if idx = 0 then
            aplicarFiltro(texto)
        else if idx = 1 then
            aplicarFiltro("")
        end if
        return
    end if

    if m.modoDialogo = "nombre" then
        if idx = 0 and texto <> "" then
            m.listasM3U.Push({ titulo: texto, url: m.urlPendiente })
            guardarListasM3U()
            m.estado.text = "Lista guardada. La encuentras en TV y radio en vivo"
        end if
        return
    end if

    if texto = "" or texto = "https://" then return

    if idx = 0 then
        if m.modoDialogo = "url" then
            m.completo = true
            reproducir([{ titulo: texto, url: texto }], 0)
        else
            m.origenPreset = false
            m.nombrePreset = "Lista M3U"
            cargarM3U(texto)
        end if
    else if idx = 1 and m.modoDialogo = "url" then
        m.guardada.Push({ titulo: texto, url: texto })
        guardar()
        m.estado.text = "Guardado en Mi lista"
    else if idx = 1 and m.modoDialogo = "m3u" then
        m.urlPendiente = texto
        pedirTexto("nombre")
    end if
end sub

' ------------------------- Listas M3U remotas -------------------------

sub cargarM3U(url as string)
    m.estado.text = "Descargando lista..."
    m.tarea = CreateObject("roSGNode", "M3UTask")
    m.tarea.observeField("resultado", "alResultadoM3U")
    m.tarea.observeField("error", "alErrorM3U")
    m.tarea.url = url
    m.tarea.control = "RUN"
end sub

sub alResultadoM3U()
    m.ultimaM3U = m.tarea.resultado
    if m.autoInicio then
        m.autoInicio = false
        abrirItems(m.tarea.resultado, m.nombrePreset)
        if m.actual.Count() > 0 then
            m.autoIntentos = 10
            iniciarPreview(0)
        end if
        return
    end if
    abrirItems(m.tarea.resultado, m.nombrePreset)
    if m.todos.Count() > 100 and contarCategorias() >= 2 then mostrarCategorias()
end sub

sub alErrorM3U()
    m.autoInicio = false
    m.estado.text = m.tarea.error
end sub

' ------------------------- Categorias (group-title) -------------------------

' Devuelve [{nombre, n}] ordenado por nombre; los canales sin grupo van en "Sin categoria"
function calcularCategorias() as object
    conteo = {}
    nombres = []
    for each it in m.todos
        g = campo(it, "grupo")
        if g = "" then g = "Sin categoria"
        k = LCase(g)
        if conteo.DoesExist(k) then
            conteo[k].n = conteo[k].n + 1
        else
            conteo[k] = { nombre: g, n: 1 }
            nombres.Push(g)
        end if
    end for
    nombres.Sort("i")

    res = []
    for each g in nombres
        res.Push(conteo[LCase(g)])
    end for
    return res
end function

function contarCategorias() as integer
    return calcularCategorias().Count()
end function

sub mostrarCategorias()
    m.categorias = calcularCategorias()
    m.modoLista = "categorias"
    m.enCategoria = false

    raiz = CreateObject("roSGNode", "ContentNode")
    raiz.createChild("ContentNode").title = "Todas (" + m.todos.Count().ToStr() + ")"
    for each c in m.categorias
        raiz.createChild("ContentNode").title = c.nombre + " (" + c.n.ToStr() + ")"
    end for

    m.lista.content = raiz
    m.encabezado.text = "Categorias de " + m.tituloBase
    m.encabezado.visible = true
    m.lista.visible = true
    m.lista.setFocus(true)
    m.estado.text = "Elige una categoria"
end sub

sub alElegirCategoria(idx as integer)
    if idx = 0 then
        sel = m.todos
        nombre = "Todas"
    else
        c = m.categorias[idx - 1]
        nombre = c.nombre
        clave = LCase(c.nombre)
        sel = []
        for each it in m.todos
            g = campo(it, "grupo")
            if g = "" then g = "Sin categoria"
            if LCase(g) = clave then sel.Push(it)
        end for
    end if

    m.completa = sel
    m.actual = sel
    m.enCategoria = true
    mostrarItems(m.tituloBase + " / " + nombre)
end sub

' ------------------------- Favoritos y recientes -------------------------

' Menu de opciones (tecla *) sobre el canal enfocado
sub mostrarAcciones()
    idx = m.lista.itemFocused
    m.itemAccion = invalid
    nombre = "Opciones"
    if idx >= 0 and idx < m.actual.Count() then
        m.itemAccion = m.actual[idx]
        nombre = m.itemAccion.titulo
    end if

    ids = ["filtrar"]
    etiquetas = ["Filtrar por nombre"]

    if contarCategorias() >= 2 then
        ids.Push("categorias")
        etiquetas.Push("Ver por categoria")
    end if

    if m.actual.Count() <> m.completa.Count() then
        ids.Push("quitar")
        etiquetas.Push("Quitar filtro")
    end if

    if m.itemAccion <> invalid then
        if m.fuente = "favoritos" then
            ids.Push("quitarfav")
            etiquetas.Push("Quitar de favoritos")
        else
            ids.Push("agregarfav")
            etiquetas.Push("Agregar a favoritos")
        end if
    end if

    if m.fuente = "recientes" then
        ids.Push("borrarrec")
        etiquetas.Push("Borrar historial")
    end if

    ids.Push("cancelar")
    etiquetas.Push("Cancelar")
    m.accionesIds = ids

    m.modoDialogo = "acciones"
    m.dlg = CreateObject("roSGNode", "StandardMessageDialog")
    m.dlg.title = "Opciones"
    m.dlg.message = [nombre]
    m.dlg.buttons = etiquetas
    m.dlg.observeFieldScoped("buttonSelected", "alBotonDialogo")
    m.top.dialog = m.dlg
end sub

sub ejecutarAccion(idx as integer)
    if idx < 0 or idx >= m.accionesIds.Count() then return
    id = m.accionesIds[idx]

    if id = "filtrar" then
        pedirTexto("filtro")
    else if id = "categorias" then
        mostrarCategorias()
    else if id = "quitar" then
        aplicarFiltro("")
    else if id = "agregarfav" then
        if m.itemAccion <> invalid then agregarFavorito(m.itemAccion)
    else if id = "quitarfav" then
        if m.itemAccion <> invalid then
            nuevos = []
            for each f in m.favoritos
                if f.url <> m.itemAccion.url then nuevos.Push(f)
            end for
            m.favoritos = nuevos
            escribirRegistro("favoritos", m.favoritos)
            abrirItems(m.favoritos, "Favoritos", "favoritos")
            m.estado.text = "Quitado de favoritos"
        end if
    else if id = "borrarrec" then
        m.recientes = []
        escribirRegistro("recientes", m.recientes)
        abrirItems(m.recientes, "Recientes", "recientes")
    end if
end sub

sub agregarFavorito(item as object)
    for each f in m.favoritos
        if f.url = item.url then
            m.estado.text = "Ya esta en favoritos"
            return
        end if
    end for
    m.favoritos.Push({ titulo: item.titulo, url: item.url, logo: campo(item, "logo"), grupo: campo(item, "grupo"), radio: esRadio(item, formatoDe(item.url, "")) })
    escribirRegistro("favoritos", m.favoritos)
    m.estado.text = "Agregado a favoritos"
end sub

' Guarda el canal al frente del historial (sin repetidos, maximo 30)
sub registrarReciente(item as object)
    nuevo = [{ titulo: item.titulo, url: item.url, logo: campo(item, "logo"), grupo: campo(item, "grupo"), radio: esRadio(item, formatoDe(item.url, "")) }]
    for each r in m.recientes
        if r.url <> item.url and nuevo.Count() < 30 then nuevo.Push(r)
    end for
    m.recientes = nuevo
    escribirRegistro("recientes", m.recientes)
end sub

function leerRegistro(clave as string) as object
    sec = CreateObject("roRegistrySection", "OpenPlayer")
    if sec.Exists(clave) then
        datos = ParseJson(sec.Read(clave))
        if datos <> invalid then return datos
    end if
    return []
end function

sub escribirRegistro(clave as string, datos as object)
    sec = CreateObject("roRegistrySection", "OpenPlayer")
    sec.Write(clave, FormatJson(datos))
    sec.Flush()
end sub

' ------------------------- Pantalla de radio -------------------------

' Valor de texto de un campo del elemento, o "" si no existe
function campo(item as object, clave as string) as string
    v = item[clave]
    if v = invalid then return ""
    if type(v) = "roString" or type(v) = "String" then return v
    return ""
end function

' Decide si un elemento es audio: por formato, por marca guardada, por grupo o por nombre de la lista
function esRadio(item as object, fmt as string) as boolean
    if fmt = "mp3" or fmt = "aac" or fmt = "flac" or fmt = "mka" then return true

    r = item["radio"]
    if r <> invalid and type(r) = "roBoolean" and r then return true

    g = LCase(campo(item, "grupo"))
    if Instr(1, g, "radio") > 0 then return true
    if not m.origenPreset then return false

    t = LCase(m.tituloBase)
    if Instr(1, t, "radio") > 0 and Instr(1, t, "tv") = 0 then return true
    if Instr(1, t, "musica") > 0 then return true
    return false
end function

sub actualizarPantallaRadio(item as object, radio as boolean)
    if not radio then
        m.radioGrupo.visible = false
        return
    end if

    m.radioNombre.text = item.titulo
    logo = campo(item, "logo")
    if logo <> "" then
        m.radioLogo.uri = logo
        m.radioLogo.visible = true
        m.radioIcono.visible = false
    else
        m.radioLogo.visible = false
        m.radioIcono.visible = true
    end if
    m.radioEstado.text = "Cargando..."
    m.radioGrupo.visible = true
end sub

' ------------------------- Aviso sobre el video -------------------------

sub mostrarAviso(texto as string, segundos as float)
    m.aviso.text = texto
    m.avisoGrupo.visible = true
    m.avisoTimer.control = "stop"
    m.avisoTimer.duration = segundos
    m.avisoTimer.control = "start"
end sub

sub alAvisoTimer()
    m.avisoGrupo.visible = false
end sub

function esFavorito(url as string) as boolean
    for each f in m.favoritos
        if f.url = url then return true
    end for
    return false
end function

' Agrega a favoritos el canal que se esta reproduciendo
sub agregarFavoritoActual()
    if m.ultimosItems = invalid then return
    idx = m.ultimoInicio + m.video.contentIndex
    if idx >= 0 and idx < m.ultimosItems.Count() then
        agregarFavorito(m.ultimosItems[idx])
        mostrarAviso(m.estado.text, 2.5)
    end if
end sub

' ------------------------- Listas M3U propias -------------------------

' Tus listas guardadas van primero, luego las predefinidas
function listaPresets() as object
    res = []
    for each l in m.listasM3U
        res.Push({ titulo: "[Mia] " + l.titulo, url: l.url, propia: true })
    end for
    for each p in presets()
        res.Push({ titulo: p.titulo, url: p.url, propia: false })
    end for
    return res
end function

function cargarListasM3U() as object
    sec = CreateObject("roRegistrySection", "OpenPlayer")
    if sec.Exists("listasm3u") then
        datos = ParseJson(sec.Read("listasm3u"))
        if datos <> invalid then return datos
    end if
    return []
end function

sub guardarListasM3U()
    sec = CreateObject("roRegistrySection", "OpenPlayer")
    sec.Write("listasm3u", FormatJson(m.listasM3U))
    sec.Flush()
end sub

sub borrarListaPropia(idx as integer)
    if idx >= 0 and idx < m.listasM3U.Count() then
        m.listasM3U.Delete(idx)
        guardarListasM3U()
        mostrarPresets()
        m.estado.text = "Lista borrada"
    else
        m.estado.text = "Solo puedes borrar las listas marcadas [Mia]"
    end if
end sub

' ------------------------- Persistencia (registro de Roku) -------------------------

function cargarGuardada() as object
    sec = CreateObject("roRegistrySection", "OpenPlayer")
    if sec.Exists("lista") then
        datos = ParseJson(sec.Read("lista"))
        if datos <> invalid then return datos
    end if
    return []
end function

sub guardar()
    sec = CreateObject("roRegistrySection", "OpenPlayer")
    sec.Write("lista", FormatJson(m.guardada))
    sec.Flush()
end sub

' ------------------------- Teclas -------------------------

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false

    if key = "options" and m.video.visible and m.completo then
        agregarFavoritoActual()
        return true
    end if

    if m.video.visible and m.completo and (key = "up" or key = "down") then
        if key = "up" then
            zapear(-1)
        else
            zapear(1)
        end if
        return true
    end if

    if key = "play" and m.lista.visible and m.lista.hasFocus() and m.modoLista = "items" and not m.completo then
        idx = m.lista.itemFocused
        if m.enPreview and m.previewValido and indiceActual() = idx and m.video.state <> "error" then
            irCompleto()
        else
            m.completo = true
            m.previewValido = m.enPreview
            reproducir(m.actual, idx)
        end if
        return true
    end if

    if key = "back" then
        if m.video.visible and m.completo then
            cerrarVideo()
            return true
        else if m.buscador.hasFocus() then
            salirBuscador()
            return true
        else if m.lista.hasFocus() then
            if m.modoLista = "items" and m.enCategoria then
                mostrarCategorias()
            else if (m.modoLista = "items" or m.modoLista = "categorias") and m.origenSelector <> "" then
                mostrarSelector(m.origenSelector)
            else if (m.modoLista = "items" or m.modoLista = "categorias") and m.origenPreset then
                mostrarPresets()
            else
                m.menu.setFocus(true)
            end if
            return true
        end if
    else if m.buscador.hasFocus() then
        if key = "OK" then
            pedirTexto("buscar")
        else if key = "down" or key = "left" then
            salirBuscador()
        end if
        return true
    else if key = "up" and (m.menu.hasFocus() or m.lista.hasFocus()) then
        enfocarBuscador()
        return true
    else if key = "left" and m.lista.hasFocus() then
        m.menu.setFocus(true)
        return true
    else if key = "right" and m.menu.hasFocus() and m.lista.visible then
        m.lista.setFocus(true)
        return true
    else if key = "right" and (m.menu.hasFocus() or m.lista.hasFocus()) then
        enfocarBuscador()
        return true
    else if key = "options" and m.lista.hasFocus() then
        if m.modoLista = "items" then
            mostrarAcciones()
        else if m.modoLista = "presets" then
            borrarListaPropia(m.lista.itemFocused)
        end if
        return true
    end if
    return false
end function
