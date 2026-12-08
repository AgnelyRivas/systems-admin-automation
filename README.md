# Automatización de tareas en Linux y Windows

Laboratorio de administración de sistemas centrado en dos operaciones habituales: el alta de usuarios en Linux a partir de un listado y la copia interactiva de un registro de eventos en Windows. El objetivo es reducir el trabajo repetitivo y controlar los errores mediante scripts de Bash y Batch.

El repositorio contiene las evidencias del laboratorio realizado y versiones revisadas de los scripts. Las correcciones posteriores se identifican expresamente; las capturas corresponden a la ejecución original, no a las versiones revisadas.

## Entorno del laboratorio

- **VirtualBox** sobre un equipo Windows, con dos máquinas virtuales independientes.
- **Ubuntu Desktop:** terminal, Bash, GNU nano, `sudo`, `useradd`.
- **Windows Server 2022:** Bloc de notas, CMD, `CHOICE`, `IF ERRORLEVEL`, `md` y `copy`.
- **VirtualBox Guest Additions:** portapapeles compartido para facilitar la edición de texto.

No se necesita comunicación de red entre las máquinas virtuales para reproducir estas operaciones. No se documentan configuraciones de red que no se hayan verificado.

```mermaid
flowchart TD
    HOST["Windows anfitrión · VirtualBox"]
    HOST --> LINUX["VM Ubuntu Desktop"]
    HOST --> WIN["VM Windows Server 2022"]
    LINUX --> BASH["Bash · alta de cuentas"]
    WIN --> BATCH["Batch · copia de System.evtx"]
    BASH --> USERS["Cuentas locales y directorios personales"]
    BATCH --> BACKUP["Carpeta local Backup_Inteligente"]
```

## 1. Alta masiva de usuarios en Linux

### Procedimiento del laboratorio

Se creó el fichero `nuevos_empleados.txt` con tres nombres de ejemplo, uno por línea:

```text
carlos
laura
marta
```

El script `alta_masiva.sh` comprobaba que existía el fichero antes de recorrer los nombres con un bucle `FOR`. Por cada nombre ejecutaba `sudo useradd -m -s /bin/bash` para crear una cuenta local con directorio personal y Bash como intérprete.

Comandos utilizados durante la práctica:

```bash
nano nuevos_empleados.txt
nano alta_masiva.sh
chmod +x alta_masiva.sh
./alta_masiva.sh
tail -n 3 /etc/passwd
```

La condición `[ ! -f nuevos_empleados.txt ]` comprueba si el archivo no es un fichero regular. En ese caso el script original finaliza con un error antes de iniciar el bucle.

![Script Bash en el editor](docs/images/01-bash-script.png)

*Edición del script original con el condicional y el bucle de alta.*

![Resultado de la creación de usuarios](docs/images/02-bash-result.png)

*La terminal muestra las altas de los tres usuarios de ejemplo y sus entradas en /etc/passwd. Se han ocultado los identificadores y las rutas personales.*

La comprobación con `tail` fue suficiente para observar las últimas entradas en ese momento; no es una búsqueda fiable de usuarios en un entorno con cambios concurrentes. El campo `x` del fichero no es una contraseña en texto plano.

### Versión revisada disponible

Archivo: [alta_masiva.sh](scripts/linux/alta_masiva.sh). Mantiene el bucle `FOR`, pero carga el fichero por líneas, valida los nombres, evita recrear cuentas existentes y comprueba el resultado de cada alta. Al finalizar muestra el número de cuentas creadas, existentes y errores.

Para reproducirla, abrir la terminal en Ubuntu, situarse en la raíz del repositorio y ejecutar:

```bash
cd scripts/linux
chmod +x alta_masiva.sh
./alta_masiva.sh
```

El script usa [nuevos_empleados.txt](scripts/linux/nuevos_empleados.txt) por defecto. Opcionalmente acepta como primer argumento otro fichero de texto con un nombre por línea. Necesita permisos de `sudo` para crear cuentas. No define contraseñas ni habilita acceso remoto.

Para verificar las cuentas de forma específica, se recomienda:

```bash
getent passwd carlos laura marta
```

Esta última comprobación es una mejora propuesta; la evidencia original utiliza `tail`.

**Precaución:** ejecutar únicamente en una máquina virtual de pruebas con autorización administrativa. Revisar el listado antes de iniciar el alta; una ejecución puede modificar la base local de usuarios. Las cuentas reales y sus credenciales no deben guardarse en el repositorio. La versión revisada no realiza una importación CSV completa ni incluye asignación de grupos, contraseñas o políticas de acceso.

## 2. Copia interactiva de un registro de Windows

### Procedimiento del laboratorio

En Windows Server se creó `admin_backup.bat` en el Bloc de notas y se guardó como archivo Batch. Se abrió CMD como administrador, se accedió al escritorio y se ejecutó el script:

```bat
cd /d "%USERPROFILE%\Desktop"
admin_backup.bat
```

El script ofrecía las opciones `S` y `N` mediante `CHOICE /C SN`. Tras seleccionar `S`, comprobaba si existía la carpeta `C:\Backup_Inteligente`, la creaba si era necesario y ejecutaba la copia del registro `System.evtx`.

```bat
copy C:\Windows\System32\winevt\Logs\System.evtx C:\Backup_Inteligente\
```

El resultado de `copy` se consultaba inmediatamente con `IF ERRORLEVEL 1`. Esta condición significa que el código devuelto es igual o superior a 1; en condiciones normales, 0 indica éxito. Las comprobaciones de `CHOICE` se hacen de mayor a menor.

![Script Batch en el Bloc de notas](docs/images/06-batch-script.png)

*Código original del menú, creación de la carpeta y tratamiento del resultado de la copia.*

![Resultado de la copia de seguridad](docs/images/07-batch-result.png)

*La consola muestra la selección S, la creación de la carpeta, un archivo copiado y el mensaje de éxito.*

### Versión revisada disponible

Archivo: [admin_backup.bat](scripts/windows/admin_backup.bat). Conserva la operación de copia directa, con comprobación del origen, creación del destino, gestión explícita de errores de `CHOICE` y rechazo de sobrescritura de una copia existente. Emplea `%SystemRoot%` y `%SystemDrive%` en lugar de fijar la letra de unidad.

Para reproducirla, abrir CMD como administrador, situarse en la raíz del repositorio y ejecutar:

```bat
cd scripts\windows
admin_backup.bat
```

Pulsar `S` para copiar o `N` para cancelar. En el caso de éxito se recomienda confirmar la existencia del archivo con:

```bat
dir "%SystemDrive%\Backup_Inteligente\System.evtx"
```

La captura del laboratorio acredita el mensaje de copia correcta, pero no una restauración ni una comprobación independiente de la integridad del archivo. Como el registro puede estar activo, una copia directa puede fallar por bloqueo o no ofrecer garantías de consistencia. En una operación real se recomienda utilizar la herramienta de exportación de eventos de Windows, con un destino autorizado y previamente creado:

```bat
wevtutil epl System "%SystemDrive%\Backup_Inteligente\System_export.evtx"
```

La exportación es una alternativa recomendada, no una operación realizada en la práctica. Si la copia directa falla, puede quedar un archivo parcial: debe revisarse antes de repetir la operación; el script no lo elimina automáticamente. Los archivos EVTX pueden contener información sensible del sistema; nunca se incluyen en el repositorio.

## 3. Pruebas y resultados

| Operación | Resultado acreditado |
| --- | --- |
| Alta de tres cuentas en Ubuntu | Se muestran las tres entradas en /etc/passwd. |
| Copia del registro System en Windows | CMD informa de un archivo copiado y muestra el mensaje de éxito. |
| Instalación de Guest Additions | Se documenta el inicio del instalador; posteriormente se confirmó en la conversación que el portapapeles funcionaba. |

Se han añadido pruebas automatizadas de la **versión revisada de Bash**. Mediante sustitutos locales de `getent` y `sudo`, se comprueban seis escenarios sin crear usuarios reales ni modificar el sistema anfitrión:

```bash
bash tests/test_alta_masiva.sh
```

Resultado de la revisión: **6 de 6 pruebas superadas**. Los escenarios incluyen fichero ausente y vacío, alta válida, cuentas existentes, duplicados, CRLF y errores de consulta o alta. La versión revisada de Batch se ha inspeccionado estáticamente; requiere una ejecución adicional en Windows para confirmar su comportamiento.

Consulta el [plan de pruebas y limitaciones](docs/pruebas.md) para distinguir la evidencia del laboratorio de las validaciones propuestas.

## 4. Incidencia resuelta

Durante la preparación de Windows, al insertar el CD de Guest Additions no apareció automáticamente el instalador. Se abrió el Explorador de archivos, se localizó el ejecutable correspondiente y se inició la instalación. Después del reinicio se comprobó el portapapeles compartido copiando texto desde el equipo anfitrión hacia el invitado.

El procedimiento y sus tres capturas están recogidos en [Configuración del portapapeles compartido](docs/guest-additions.md). La transferencia de archivos entre equipos no se validó en esta práctica.

## 5. Competencias aplicadas

- Automatización administrativa con Bash y Batch.
- Uso de bucles y estructuras condicionales.
- Lectura de datos externos y creación de cuentas locales con privilegios.
- Copia de archivos, control de códigos de salida y comprobación de resultados.
- Preparación de laboratorios virtualizados y documentación de evidencias.
- Identificación de limitaciones de los scripts y tratamiento de información sensible.

La automatización permite procesar una lista de usuarios sin rellenar un formulario por cada cuenta. El ahorro de tiempo y la reducción de errores manuales son ventajas esperables, aunque en este laboratorio no se midieron tiempos ni tasas de error ni se realizaron altas de 150 cuentas.

## Estructura del repositorio

```text
README.md
scripts/
  linux/
    alta_masiva.sh
    nuevos_empleados.txt
  windows/
    admin_backup.bat
tests/
  test_alta_masiva.sh
docs/
  guest-additions.md
  pruebas.md
  privacidad.md
  images/
    01-bash-script.png
    02-bash-result.png
    03-guest-additions-menu.png
    04-guest-additions-media.png
    05-guest-additions-setup.png
    06-batch-script.png
    07-batch-result.png
.gitattributes
.gitignore
```

Todas las capturas son evidencias reales recortadas o censuradas. No se incluyen originales ni registros de eventos. Véase [privacidad de los recursos](docs/privacidad.md).

## Referencias técnicas

- [GNU Bash Reference Manual](https://www.gnu.org/software/bash/manual/html_node/Basic-Shell-Features.html)
- [Microsoft Learn: choice](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/choice)
- [Microsoft Learn: copy](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/copy)
- [Microsoft Learn: wevtutil](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/wevtutil)
