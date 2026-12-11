sub init()
    m.top.functionName = "ejecutar"
end sub

sub ejecutar()
    xfer = CreateObject("roUrlTransfer")
    xfer.SetCertificatesFile("common:/certs/ca-bundle.crt")
    xfer.InitClientCertificates()
    xfer.EnableFreshConnection(true)
    xfer.EnableEncodings(true)
    xfer.SetUrl(m.top.url)

    texto = xfer.GetToString()
    if texto = invalid or texto = "" then
        m.top.error = "No se pudo descargar la lista"
        return
    end if

    items = parsearM3U(texto)
    if items.Count() = 0 then
        m.top.error = "La lista no tiene canales validos"
        return
    end if
    m.top.resultado = items
end sub
