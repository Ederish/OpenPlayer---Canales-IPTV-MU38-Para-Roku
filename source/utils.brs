' ---------- Utilidades compartidas (MainScene y M3UTask) ----------

function terminaCon(s as string, sufijo as string) as boolean
    return Len(s) >= Len(sufijo) and Right(s, Len(sufijo)) = sufijo
end function

' Devuelve el streamFormat de Roku segun la extension, o "" si no se puede saber
function detectarFormato(url as string) as string
    u = LCase(url)
    q = Instr(1, u, "?")
    if q > 0 then u = Left(u, q - 1)

    if terminaCon(u, ".m3u8") then return "hls"
    if terminaCon(u, ".mpd") then return "dash"
    if terminaCon(u, ".mkv") then return "mkv"
    if terminaCon(u, ".mka") then return "mka"
    if terminaCon(u, ".mp3") then return "mp3"
    if terminaCon(u, ".aac") then return "aac"
    if terminaCon(u, ".flac") then return "flac"
    if terminaCon(u, ".ts") then return "ts"
    if terminaCon(u, ".ism") or terminaCon(u, "/manifest") then return "smooth"
    if terminaCon(u, ".mp4") or terminaCon(u, ".m4v") or terminaCon(u, ".mov") then return "mp4"
    return ""
end function

' Extrae el nombre del canal de una linea #EXTINF (soporta atributos con comas entre comillas)
function extraerTitulo(l as string) as string
    ultimaComilla = 0
    desde = 1
    while true
        p = Instr(desde, l, Chr(34))
        if p = 0 then exit while
        ultimaComilla = p
        desde = p + 1
    end while
    coma = Instr(ultimaComilla + 1, l, ",")
    if coma > 0 then return Mid(l, coma + 1).Trim()
    return ""
end function

' Valor de un atributo tipo nombre="valor" dentro de una linea #EXTINF
function extraerAtributo(l as string, nombre as string) as string
    clave = nombre + "=" + Chr(34)
    p = Instr(1, l, clave)
    if p = 0 then return ""
    inicio = p + Len(clave)
    fin = Instr(inicio, l, Chr(34))
    if fin = 0 then return ""
    return Mid(l, inicio, fin - inicio)
end function

' Convierte texto M3U / M3U8 (lista de canales) en [{titulo, url, logo, grupo}]
function parsearM3U(texto as string) as object
    items = []
    titulo = ""
    logo = ""
    grupo = ""
    lineas = texto.Split(Chr(10))
    for each linea in lineas
        l = linea.Trim()
        if l <> "" then
            if Left(l, 8) = "#EXTINF:" then
                titulo = extraerTitulo(l)
                logo = extraerAtributo(l, "tvg-logo")
                grupo = extraerAtributo(l, "group-title")
            else if Left(l, 1) <> "#" then
                ' Quita sufijos estilo Kodi: url|User-Agent=...
                barra = Instr(1, l, "|")
                if barra > 0 then l = Left(l, barra - 1)
                if Left(LCase(l), 4) = "http" then
                    if titulo = "" then titulo = l
                    items.Push({ titulo: titulo, url: l, logo: logo, grupo: grupo })
                end if
                titulo = ""
                logo = ""
                grupo = ""
            end if
        end if
    end for
    return items
end function

' Nombre sugerido para una lista guardada: el host de la URL
function nombreSugerido(url as string) as string
    s = url
    p = Instr(1, s, "://")
    if p > 0 then s = Mid(s, p + 3)
    p = Instr(1, s, "/")
    if p > 0 then s = Left(s, p - 1)
    if Left(LCase(s), 4) = "www." then s = Mid(s, 5)
    return s
end function
