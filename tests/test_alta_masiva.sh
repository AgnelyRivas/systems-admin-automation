#!/bin/bash
set -euo pipefail
base=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
script="$base/scripts/linux/alta_masiva.sh"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/bin"
export MOCK_CALLS="$tmp/calls"
export PATH="$tmp/bin:$PATH"
cat > "$tmp/bin/getent" <<'MOCK'
#!/bin/bash
[[ $# -eq 2 && $1 == passwd ]] || exit 3
case "$2" in
    existente) exit 0 ;;
    consulta_error) exit 3 ;;
    *) grep -Fxq -- "$2" "$MOCK_CALLS" && exit 0; exit 2 ;;
esac
MOCK
cat > "$tmp/bin/sudo" <<'MOCK'
#!/bin/bash
[[ $# -eq 7 && $1 == -- && $2 == useradd && $3 == -m && $4 == -s && $5 == /bin/bash && $6 == -- ]] || exit 4
[[ $7 != fallo ]] || exit 9
printf '%s\n' "$7" >> "$MOCK_CALLS"
MOCK
chmod +x "$tmp/bin/"*
bash -n "$script"
run() {
    local expected=$1 input=$2 message=$3 result=0
    : > "$MOCK_CALLS"
    bash "$script" "$input" > "$tmp/out" 2>&1 || result=$?
    [[ $result -eq $expected ]] || { cat "$tmp/out"; exit 1; }
    grep -Fq -- "$message" "$tmp/out"
}
run 1 "$tmp/no-existe" 'se requiere un fichero'
[[ ! -s "$MOCK_CALLS" ]]
echo 'OK: fichero ausente'
touch "$tmp/vacio"
run 1 "$tmp/vacio" 'no contiene nombres'
[[ ! -s "$MOCK_CALLS" ]]
echo 'OK: fichero vacio'
run 0 "$base/scripts/linux/nuevos_empleados.txt" '3 creadas, 0 existentes, 0 errores'
[[ $(cat "$MOCK_CALLS") == $'carlos\nlaura\nmarta' ]]
echo 'OK: tres altas simuladas'
printf 'existente\nnuevo\nnuevo\n' > "$tmp/repetidos"
run 0 "$tmp/repetidos" '1 creadas, 2 existentes, 0 errores'
[[ $(cat "$MOCK_CALLS") == nuevo ]]
echo 'OK: cuenta existente y duplicado'
printf 'ana\r\n\r\npepe' > "$tmp/crlf"
run 0 "$tmp/crlf" '2 creadas, 0 existentes, 0 errores'
[[ $(cat "$MOCK_CALLS") == $'ana\npepe' ]]
echo 'OK: CRLF, linea vacia y ultima linea sin salto'
printf '%s\n' '--root' 'dos nombres' 'fallo' 'consulta_error' 'valido' > "$tmp/invalidos"
run 1 "$tmp/invalidos" '1 creadas, 0 existentes, 4 errores'
[[ $(cat "$MOCK_CALLS") == valido ]]
echo 'OK: entradas invalidas, error de consulta y alta fallida'
echo '6/6 pruebas correctas (sin crear usuarios reales).'
