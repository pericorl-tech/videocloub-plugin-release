# VideoCloub Plugins · Distribución Oficial

Paquetes oficiales de plugins de **VideoCloub** y sus servicios asociados.

> **Versión actual:** `v4.1.2` (SDK v1) · **Web oficial:** [https://videocloub.com/plugins/](https://videocloub.com/plugins/)

## Contenido de cada Release (`v4.1.x`)

| Artefacto | Descripción | Plataformas |
|---|---|---|
| `p2p-libraries.vcp` | Plugin oficial de Bibliotecas compartidas por invitación (SDK v1: interfaz aislada y puente de permisos) | Linux / Windows (arquitectura independiente) |
| `p2p-libraries-service.zip` | Servicio independiente de Bibliotecas y conectores de red estáticos (`linux/amd64`, `linux/arm64`, `windows/amd64`, `windows/arm64`) | Linux / Windows (`amd64` y `arm64`) |
| `p2p-libraries-service.zip.sig` | Firma Ed25519 independiente del paquete de servicio | Todas |
| `SHA256SUMS.txt` y `SHA256SUMS.txt.sig` | Sumas SHA-256 de todos los artefactos y su firma Ed25519 | Todas |
| `manifest-latest.json` y `manifest-latest.json.sig` | Manifiesto JSON firmado con versiones, hashes y URLs de descarga | Todas |
| `release-public.key` | Clave pública Ed25519 de verificación | Todas |

## Requisitos

- **VideoCloub** compatible con **SDK v1** (recomendado **`v1.17.3`** o superior para los nuevos estilos y la integración con la biblioteca).
- Para el servicio independiente (`p2p-libraries-service.zip`): Python 3 con `cryptography` y los módulos Python de VideoCloub accesibles (`pywin32` adicional en Windows).

## Instalación (`v4.1.2`)

La versión 4.1.2 adapta la barra de acciones y los formularios a pantallas pequeñas. Para actualizar desde la 4.1.1 conserva el directorio de datos del servicio y revisa los permisos antes de confirmar la actualización.

1. Descarga **`p2p-libraries.vcp`**, **`p2p-libraries-service.zip`** y los archivos de firma desde [Releases](https://github.com/pericorl-tech/videocloub-plugin-release/releases/latest).
2. Verifica las firmas Ed25519 y las sumas SHA-256 antes de instalar.
3. Despliega el servicio independiente (`p2p-libraries-service.zip`) con un directorio de datos privado y configura `VIDEOCLOUB_PLUGIN_SOCKET_P2P_LIBRARIES` en el entorno de arranque de VideoCloub (o la canalización `\\.\pipe\videocloub-p2p-libraries` en Windows).
4. En VideoCloub, abre **Ajustes → Plugins**, sube **`p2p-libraries.vcp`**, comprueba la huella del editor y concede los permisos que desees activar (`ui.register`, `service.invoke`, `service.lifecycle`, `library.availability`, `library.catalog`, `library.source.read`, `library.project`, `playback.register`, `playback.external` y, opcionalmente, `library.background`).

Para instrucciones detalladas de instalación, migración desde `3.x` y uso diario, consulta la [Guía de Interconexión de Bibliotecas](https://videocloub.com/docs/interconexion-bibliotecas/).

## Verificación de integridad y firma Ed25519

Comprueba que la clave pública coincide con la del editor en el que confías. Desde el directorio que contiene todos los archivos de la versión, verifica la firma y las sumas de comprobación.

```bash
openssl pkeyutl -verify -pubin -inkey release-public.key -rawin \
  -in SHA256SUMS.txt -sigfile <(base64 -d SHA256SUMS.txt.sig)
sha256sum -c SHA256SUMS.txt
```

> **Nota sobre versiones anteriores (`3.x`):** Los scripts de `installer-linux/` e `installer-windows/` de este repositorio corresponden al sidecar independiente `videocloub-p2p-daemon` utilizado en ramas `2.x`/`3.x`. A partir de la `4.x`, el conector de red se distribuye dentro de `p2p-libraries-service.zip`.
