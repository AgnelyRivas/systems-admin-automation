# Privacidad de las evidencias

Las imágenes publicadas se obtuvieron de las capturas originales del laboratorio. Se conservaron únicamente zonas relevantes para demostrar el proceso y los resultados, sin reconstruir el contenido.

| Imagen | Tratamiento aplicado |
| --- | --- |
| 01-bash-script.png | Recorte del editor; se excluye el escritorio, la cabecera de la VM y la identidad de la terminal. |
| 02-bash-result.png | Recorte de la consola y máscaras opacas sobre identidad de sesión, identificadores UID/GID y rutas de directorios personales. |
| 03-guest-additions-menu.png | Se conserva únicamente el menú de VirtualBox. |
| 04-guest-additions-media.png | Se conserva la lista de ejecutables Windows; se excluye el resto del Explorador y escritorio. |
| 05-guest-additions-setup.png | Recorte del instalador y ocultación de su versión concreta. |
| 06-batch-script.png | Recorte del Bloc de notas; se excluyen el escritorio y las cabeceras exteriores. |
| 07-batch-result.png | Recorte de la salida de CMD y máscara opaca sobre la ruta del perfil de usuario. |

Las máscaras forman parte de los píxeles de las imágenes finales: no son capas editables ni desenfoques reversibles. Los PNG se volvieron a generar como RGB, sin metadatos de origen, canal alfa, texto incrustado ni perfiles EXIF/XMP. Se realizó una segunda inspección visual y reconocimiento de texto para comprobar las zonas conservadas.

Se mantienen los tres nombres de ejemplo del laboratorio, los nombres de scripts, los comandos y las rutas genéricas del sistema (no rutas de perfiles personales). No se incluyen IP, MAC, contraseñas, claves, nombres de máquinas, identificadores de usuarios ni registros de eventos. Tampoco se incluyen los documentos originales, capturas sin censurar, discos virtuales o datos de otras prácticas.

El archivo de exclusiones de Git reduce el riesgo de incorporar nuevos registros o archivos privados por error, pero no garantiza la protección de futuras modificaciones. Antes de publicar otros recursos, revisar su contenido, nombres y metadatos.

[Volver al README](../README.md)
