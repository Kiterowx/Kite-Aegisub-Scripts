# Instalar Hephaestus

[English](../FansubAutomatons.md) | Español | [Hephaestus](Hephaestus.md)

En Windows de 64 bits, descarga [`hephaestus.exe`](https://github.com/Kiterowx/Fansub-Automatons/releases/download/v2.0.0/hephaestus.exe) de la [versión 2.0.0 de Fansub Automatons](https://github.com/Kiterowx/Fansub-Automatons/releases/tag/v2.0.0). El instalador descarga las herramientas y los modelos seleccionados en la carpeta de Hephaestus.

1. Cierra Aegisub y ejecuta `hephaestus.exe`.
2. Elige **Install all** para instalar todas las herramientas. Si solo necesitas algunas, márcalas y pulsa **Install selected**. En un equipo nuevo, el instalador también puede descargar Aegisub. Si usas Aegisub portátil, selecciona la carpeta de su perfil.
3. Abre Aegisub. Las herramientas aparecen en **Automation → Hephaestus Fansubber → Automata**.

Para instalar solo Drawing desde PowerShell, ejecuta este comando en la carpeta del instalador.

```powershell
.\hephaestus.exe install --modules drawing 2>&1 | Out-Host
```

Puedes indicar varios nombres separados por comas. Los nombres admitidos son `blur`, `drawing`, `mask`, `motion`, `timing`, `muxing` y `warp`. Usa `all` para instalar las siete herramientas. Con `--home` eliges la carpeta de Hephaestus y con `--aegisub`, el perfil de Aegisub.

## Actualización y reparación

**Configure → Check → All automatons** muestra qué herramientas y dependencias están instaladas. Para añadir o reparar una herramienta, cierra Aegisub y vuelve a ejecutar el instalador con las mismas carpetas. Para actualizar las herramientas instaladas, elige **Update installed**. Si ya tienes las siete, el botón se llama **Update all**. El instalador reutiliza los archivos cuyo contenido coincide.

Si actualizas desde la edición Python 1.2.0 o 1.2.1, selecciona la carpeta de instalación y el perfil de Aegisub que ya usabas. El instalador comprueba las herramientas nuevas antes de retirar los archivos que reconoce de la versión anterior. Conserva los proyectos, los archivos que hayas modificado y los entornos de Python con paquetes adicionales. Si una herramienta anterior sigue abierta, ciérrala y vuelve a ejecutar el instalador.

## Herramientas y modelos

Timing incluye SCXvid para extraer fotogramas clave y un entorno privado de Python para separar voces. El perfil rápido usa MDX-Net y el de calidad usa BS-RoFormer. También puedes generar señales a partir de una pista de voz que ya tengas.

Muxing incluye MKVToolNix. En **Automata → Muxing → Tagged release** puedes indicar el título, el grupo, los idiomas de las pistas y los capítulos. Para elegir un motor de muxing propio, abre **Configure → Muxing engine**.
