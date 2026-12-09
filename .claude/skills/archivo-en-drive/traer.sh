#!/bin/bash
# Trae de vuelta una carpeta archivada en Drive y la deja donde estaba (o donde se le diga).
#
#   traer.sh <grupo> <nombre> [carpeta-donde-desempaquetar]
#   traer.sh corridas 2026-10-06-evaluacion-ampliada-v1
#
# Sin tercer argumento usa la carpeta original que quedó anotada en INDICE.tsv.
# Drive baja el paquete solo al leerlo; con los grandes puede tardar unos minutos.
set -euo pipefail

# La carpeta de Drive lleva el nombre de la cuenta; se busca en vez de escribirla.
ARCHIVO="${CONTENT_AUDIT_ARCHIVO:-$(ls -d "$HOME"/Library/CloudStorage/GoogleDrive-*/"Mi unidad"/proyectos/ITTM 2>/dev/null | head -1)/content-audit-archivo}"
[ -d "$(dirname "$ARCHIVO")" ] || { echo "no encuentro Google Drive montado; definí CONTENT_AUDIT_ARCHIVO" >&2; exit 4; }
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
