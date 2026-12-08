# Portapapeles compartido en VirtualBox

La preparación del laboratorio requería trasladar texto desde Windows anfitrión a Windows invitado. Se habilitó el portapapeles bidireccional y se instalaron las Guest Additions en la máquina virtual.

1. En el menú Dispositivos, seleccionar Portapapeles compartido y el modo Bidireccional.
2. Insertar la imagen del CD de Guest Additions desde ese mismo menú.
3. Si no se abre una ventana automáticamente, acceder al CD virtual mediante el Explorador de archivos.
4. Ejecutar `VBoxWindowsAdditions-amd64.exe` como administrador en el invitado de 64 bits.
5. Completar el asistente de instalación y reiniciar la máquina virtual.

![Menú Dispositivos de VirtualBox](images/03-guest-additions-menu.png)

*Opciones de integración del invitado e inserción del medio de instalación.*

![Ejecutables de Guest Additions](images/04-guest-additions-media.png)

*Localización del instalador de Windows para la arquitectura utilizada.*

![Asistente de instalación](images/05-guest-additions-setup.png)

*Inicio del asistente de instalación de Guest Additions.*

Después del reinicio se confirmó que un texto copiado en el equipo anfitrión aparecía al pegarlo en el Bloc de notas del invitado. No se realizó una prueba de transferencia de archivos ni de carpetas compartidas. Las imágenes corresponden al proceso de preparación, no a una captura de la prueba final.

**Recomendación de seguridad:** desactivar el portapapeles compartido cuando no sea necesario; evitar copiar credenciales u otros datos privados entre el anfitrión y las máquinas virtuales.

[Volver al README](../README.md)
