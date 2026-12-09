#!/bin/bash
# Trae de vuelta una carpeta archivada en Drive y la deja donde estaba (o donde se le diga).
#
#   traer.sh <grupo> <nombre> [carpeta-donde-desempaquetar]
#   traer.sh corridas 2026-10-06-evaluacion-ampliada-v1
#
# Sin tercer argumento usa la carpeta original que quedó anotada en INDICE.tsv.
# Drive baja el paquete solo al leerlo; con los grandes puede tardar unos minutos.
set -euo pipefail

ARCHIVO="${CONTENT_AUDIT_ARCHIVO:-$HOME/Library/CloudStorage/GoogleDrive-josecullen8@gmail.com/Mi unidad/proyectos/ITTM/content-audit-archivo}"
GRUPO="${1:?falta el grupo}"; NOMBRE="${2:?falta el nombre}"
PAQUETE="$ARCHIVO/$GRUPO/$NOMBRE.tar.zst"
[ -f "$PAQUETE" ] || { echo "no está en el archivo: $GRUPO/$NOMBRE (mirá INDICE.md)" >&2; exit 2; }

ORIGINAL=$(awk -F'\t' -v g="$GRUPO" -v n="$NOMBRE" '$2==g && $3==n {print $8}' "$ARCHIVO/INDICE.tsv" | tail -1)
DONDE="${3:-$(dirname "${ORIGINAL:?no hay ruta original en INDICE.tsv; pasá la carpeta de destino}")}"
mkdir -p "$DONDE"
DENTRO=$(zstd -dc "$PAQUETE" | tar -tf - | head -1 | cut -d/ -f1)
[ -e "$DONDE/$DENTRO" ] && { echo "ya existe $DONDE/$DENTRO: no piso nada" >&2; exit 3; }

zstd -dc "$PAQUETE" | tar -C "$DONDE" -xf -
echo "listo: $DONDE/$DENTRO"
