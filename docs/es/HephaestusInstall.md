# Instalar Hephaestus

[English](../HephaestusInstall.md) | Español | [Hephaestus](Hephaestus.md)

Usa el paquete completo de Hephaestus 2.4.0 para tu sistema y Aegisub de 64 bits con LuaJIT y Automation 4. La instalación funciona sin conexión, con o sin DependencyControl. Instala y actualiza la macro de inicio con el paquete de Hephaestus.

## Copia portable

Cierra Aegisub y guarda una copia de tus scripts y ajustes. Combina las carpetas `automation` y `Hephaestus` en el mismo destino. Conserva el `config.json` del editor y los demás scripts. Deja una sola copia activa de `automation/autoload/kite.Hephaestus.lua`.

| Sistema | Destino |
| --- | --- |
| Windows x64 | La carpeta que contiene `aegisub.exe`, si tienes permiso de escritura. Si está protegida, usa una carpeta aparte. |
| Linux x64 | El perfil de Automation, normalmente `~/.aegisub`, o la carpeta de un editor portable que cargue su propio `automation/autoload`. Conserva los permisos de ejecución. Hephaestus requiere glibc 2.35 o posterior y Vulkan. |
| macOS 14 o posterior en Apple Silicon | El perfil de Automation, normalmente `~/Library/Application Support/Aegisub`. Conserva los dos paquetes `.app` intactos y los permisos de ejecución. |

Si has elegido una carpeta aparte, ve a **Automation → Auto-load path** en las preferencias de Aegisub. Al final de la lista, añade `|` y la ruta completa de la nueva carpeta `automation/autoload`. Conserva las rutas anteriores y reinicia el editor.

Abre **Automation → Hephaestus → Automata**. Para comprobar la instalación, usa **Manage → Check**. El programa guarda los ajustes y los modelos opcionales en `Hephaestus`. Aegisub mantiene su propio perfil.

Si solo aparece **Install**, comprueba que la carpeta donde copiaste `automation` también contenga `Hephaestus/native.json`. En Linux puedes [comprobar la copia portátil desde la terminal](https://github.com/Kiterowx/Hephaestus#check-a-portable-copy-on-linux) para identificar las bibliotecas que faltan.

## Instalar o actualizar herramientas

Cierra Aegisub. Desde una copia nueva del paquete completo, abre `Hephaestus.exe`, `Hephaestus` o `Hephaestus.app`. En **Install → Choose Aegisub folder**, elige la carpeta de Aegisub y comprueba el destino. Marca las herramientas que necesites o pulsa **Install all**. Para actualizar, elige el mismo destino y pulsa **Update installed** o **Update all**. Al terminar, usa **Check → Check installed**.

El instalador actualiza el programa, la macro y sus módulos privados en conjunto. Conserva los archivos de `automation/include/kite` que usan otros scripts. Guarda tus cambios locales antes de sustituir una macro.

### Actualizar desde 2.2.0 o 2.2.1 en Windows

Cierra Aegisub y haz una copia de tu perfil. Abre el paquete nuevo, selecciona tu perfil habitual de Aegisub y comprueba que el destino sea la carpeta actual de Hephaestus. Pulsa **Update installed**. El instalador conserva la versión anterior y sus recursos, copia las preferencias de las herramientas y reutiliza el modelo Quality si coincide su suma de verificación. Si el archivo falta o está dañado, importa una copia válida en **Settings**. Para usar NVIDIA, importa el proveedor CUDA de esta versión.

Ejecuta **Check → Check installed** y abre las herramientas en Aegisub antes de archivar la versión anterior. Conserva la carpeta activa que indica `native.json`, las carpetas nuevas `config` y `providers` y el archivo `Hephaestus/location.txt` del perfil. Si se interrumpe la actualización, vuelve a abrir el mismo instalador y elige el mismo destino.

## Componentes opcionales

El paquete incluye Fast. Para usar Quality, abre **Settings → Import model** y selecciona el archivo original de BS-RoFormer 317. La inferencia es local y funciona sin Python ni PyTorch. Para usar NVIDIA en Windows o Linux, instala el controlador y las bibliotecas de ejecución de CUDA 12 y cuDNN 9. En **Import CUDA folder**, elige el proveedor de ONNX Runtime 1.24.4 de tu plataforma.

Si el editor carece de `get_frame`, Blur, Mask y Warp pueden leer con FFmpeg un archivo local con una sola pista de vídeo. Comprueba los fotogramas y los colores si usas filtros u otro decodificador.

Consulta [Hephaestus](https://github.com/Kiterowx/Hephaestus) para ver los comandos, los requisitos y las instrucciones de compilación.
