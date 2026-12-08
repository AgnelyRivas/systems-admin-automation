#!/bin/bash
set -u
export LC_ALL=C
base=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
archivo=${1:-"$base/nuevos_empleados.txt"}
if [[ $# -gt 1 || ! -f "$archivo" || ! -r "$archivo" ]]; then
    printf 'Error: se requiere un fichero de usuarios legible.\n' >&2
    exit 1
fi
if ! mapfile -t usuarios < "$archivo"; then
    printf 'Error al leer el fichero de usuarios.\n' >&2
    exit 1
fi
creados=0
existentes=0
errores=0
procesados=0
for entrada in "${usuarios[@]}"; do
    usuario=${entrada%$'\r'}
    [[ -z "$usuario" ]] && continue
    procesados=$((procesados + 1))
    if [[ ! "$usuario" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]]; then
        printf 'Error: nombre no valido en la entrada %d.\n' "$procesados" >&2
        errores=$((errores + 1))
        continue
    fi
    getent passwd "$usuario" >/dev/null
    estado=$?
    if [[ $estado -eq 0 ]]; then
        printf 'Cuenta existente: %s\n' "$usuario"
        existentes=$((existentes + 1))
    elif [[ $estado -ne 2 ]]; then
        printf 'Error al consultar la cuenta: %s\n' "$usuario" >&2
        errores=$((errores + 1))
    elif sudo -- useradd -m -s /bin/bash -- "$usuario"; then
        printf 'Cuenta creada: %s\n' "$usuario"
        creados=$((creados + 1))
    else
        printf 'Error al crear la cuenta: %s\n' "$usuario" >&2
        errores=$((errores + 1))
    fi
done
if [[ $procesados -eq 0 ]]; then
    printf 'Error: el fichero no contiene nombres.\n' >&2
    exit 1
fi
printf 'Resultado: %d creadas, %d existentes, %d errores.\n' "$creados" "$existentes" "$errores"
[[ $errores -eq 0 ]]
