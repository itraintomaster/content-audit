#!/bin/bash
# Empaqueta UNA carpeta en un .tar.zst dentro del archivo de Drive, la verifica y la anota en INDICE.tsv.
# No borra el original: eso se hace aparte, después de confirmar que Drive terminó de subir (ver SKILL.md).
#
#   archivar.sh <carpeta-origen> <grupo>
#   grupo: corridas | content-audit | mongo-backups   (subcarpeta dentro del archivo)
#
# Deja, en $ARCHIVO/<grupo>/:
#   <nombre>.tar.zst         la carpeta entera
#   <nombre>.lista.txt.zst   la lista de archivos que tiene adentro (para buscar sin bajar el paquete)
set -euo pipefail

ARCHIVO="${CONTENT_AUDIT_ARCHIVO:-$HOME/Library/CloudStorage/GoogleDrive-josecullen8@gmail.com/Mi unidad/proyectos/ITTM/content-audit-archivo}"
ORIGEN="${1:?falta la carpeta de origen}"
GRUPO="${2:?falta el grupo: corridas | content-audit | mongo-backups}"
NOMBRE="${3:-$(basename "$ORIGEN")}"

[ -d "$ORIGEN" ] || { echo "no existe: $ORIGEN" >&2; exit 2; }
ORIGEN="$(cd "$ORIGEN" && pwd)"
DESTINO="$ARCHIVO/$GRUPO"
mkdir -p "$DESTINO"
PAQUETE="$DESTINO/$NOMBRE.tar.zst"
LISTA="$DESTINO/$NOMBRE.lista.txt.zst"
[ -e "$PAQUETE" ] && { echo "ya existe: $PAQUETE" >&2; exit 3; }

export COPYFILE_DISABLE=1
ESPERADOS=$(find "$ORIGEN" ! -type d | wc -l | tr -d ' ')
KB=$(du -sk "$ORIGEN" | cut -f1)

tar --no-mac-metadata -C "$(dirname "$ORIGEN")" -cf - "$(basename "$ORIGEN")" | zstd -T0 -3 -q -o "$PAQUETE.parcial"

TMP=$(mktemp)
zstd -dc "$PAQUETE.parcial" | tar -tf - | grep -v '/$' > "$TMP" || true
EMPAQUETADOS=$(wc -l < "$TMP" | tr -d ' ')
if [ "$ESPERADOS" != "$EMPAQUETADOS" ]; then
  echo "NO COINCIDE $NOMBRE: en disco $ESPERADOS, en el paquete $EMPAQUETADOS" >&2
  rm -f "$PAQUETE.parcial" "$TMP"; exit 1
fi
zstd -q -19 -f "$TMP" -o "$LISTA"; rm -f "$TMP"
mv "$PAQUETE.parcial" "$PAQUETE"
SHA=$(shasum -a 256 "$PAQUETE" | cut -d' ' -f1)
BYTES=$(stat -f %z "$PAQUETE")

printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$(date +%Y-%m-%d)" "$GRUPO" "$NOMBRE" "$ESPERADOS" "$((KB/1024))" "$((BYTES/1048576))" "$SHA" "$ORIGEN" >> "$ARCHIVO/INDICE.tsv"
echo "ok $GRUPO/$NOMBRE: $ESPERADOS archivos, $((KB/1024)) MB -> $((BYTES/1048576)) MB"
