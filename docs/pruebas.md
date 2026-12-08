# Validación técnica

## Procedimientos observados en el laboratorio

| Caso | Evidencia | Resultado |
| --- | --- | --- |
| Crear usuarios mediante Bash | [Captura del código](images/01-bash-script.png) | Condicional, bucle y comando de alta. |
| Ejecutar y consultar /etc/passwd | [Captura de la terminal](images/02-bash-result.png) | Tres cuentas visibles. |
| Crear script Batch | [Captura del código](images/06-batch-script.png) | Menú interactivo y comprobación de errores. |
| Confirmar la copia con S | [Captura CMD](images/07-batch-result.png) | Un archivo copiado y mensaje de éxito. |

No se dispone de una captura del escenario de fallo, cancelación, restauración del registro o acceso a las cuentas creadas con contraseña. Tampoco se realizaron mediciones de rendimiento.

## Cambios de la revisión

| Aspecto | Código original | Versión revisada |
| --- | --- | --- |
| Lectura Bash | Sustitución de comandos, con separación por espacios y expansión de patrones. | `mapfile` y bucle sobre un array, con una entrada por línea. |
| Validación de nombres | Sin validación ni comillas en la variable. | Formato conservador, argumentos entrecomillados. |
| Resultado del alta | Mensaje final aun si un alta falla. | Comprueba cada comando y devuelve error si falla alguna operación. |
| Cuentas existentes | Se intenta recrear la cuenta. | Consulta `getent` y omite altas duplicadas. |
| Selección Batch | No diferencia valores excepcionales de CHOICE. | Distingue S, N y resultados inesperados. |
| Destino Batch | Crea la carpeta sin comprobar el resultado de md. | Comprueba errores de creación y evita sobrescribir la copia. |
| Integridad del EVTX | Mensaje de éxito de la copia. | Comprueba existencia del destino; no garantiza consistencia del registro activo. |

## Pruebas de Bash realizadas durante la preparación del repositorio

Ejecutar desde la raíz:

```bash
bash tests/test_alta_masiva.sh
```

La prueba sustituye temporalmente `sudo` y `getent` mediante ejecutables de prueba en una carpeta temporal. Los comandos no crean ni consultan cuentas reales.

| Caso | Resultado |
| --- | --- |
| Fichero ausente | Correcto, devuelve código 1 sin altas. |
| Fichero vacío | Correcto, devuelve código 1 sin altas. |
| Tres nombres válidos | Correcto, simula tres altas y devuelve 0. |
| Usuarios existentes y duplicados | Correcto, solo simula el alta nueva. |
| CRLF, líneas vacías y última línea sin salto | Correcto, simula dos altas. |
| Nombres inválidos y errores de consulta/alta | Correcto, procesa el nombre válido y devuelve 1. |

También se ejecutó `bash -n` para comprobar sintaxis. Estas pruebas no sustituyen una ejecución de integración en una VM autorizada.

## Pruebas propuestas para la versión revisada de Batch

Pendientes: realizar en Windows Server, desde una consola elevada y con una carpeta de destino de laboratorio que no contenga copias importantes.

| Escenario | Comportamiento esperado |
| --- | --- |
| Elegir N | Cancela sin copiar. |
| Elegir S con origen accesible y destino inexistente | Crea carpeta y copia el registro. |
| Repetir con System.evtx ya presente | Rechaza sobrescritura. |
| Destino no escribible | Informa de error y devuelve 1. |
| Origen no accesible o bloqueado | Informa de error y devuelve 1. |
| Consulta del resultado | Comprobar el archivo, y si procede abrirlo con el Visor de eventos. |

No se indujeron fallos en el sistema Windows ni se ejecutó la versión revisada en ese sistema durante la preparación del repositorio.

[Volver al README](../README.md)
