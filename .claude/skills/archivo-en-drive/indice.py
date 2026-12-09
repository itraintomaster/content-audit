#!/usr/bin/env python3
"""Rearma INDICE.md del archivo de Drive a partir de INDICE.tsv y de las listas de cada paquete.

    python3 indice.py

INDICE.tsv lo escribe archivar.sh (una fila por paquete). INDICE.md es lo que lee una persona o un
agente: qué hay, de cuándo, cuánto pesa, dónde estaba, y qué tiene adentro en el primer nivel.
"""
import collections
import glob
import os
import subprocess
import sys

def _archivo():
    """La carpeta de Drive lleva el nombre de la cuenta: se busca en vez de escribirla."""
    if os.environ.get("CONTENT_AUDIT_ARCHIVO"):
        return os.environ["CONTENT_AUDIT_ARCHIVO"]
    montajes = sorted(glob.glob(os.path.expanduser("~/Library/CloudStorage/GoogleDrive-*/Mi unidad/proyectos/ITTM")))
    if not montajes:
        sys.exit("no encuentro Google Drive montado; definí CONTENT_AUDIT_ARCHIVO")
    return os.path.join(montajes[0], "content-audit-archivo")


ARCHIVO = _archivo()
TITULOS = {
    "corridas": "Corridas (estaban en `~/projects/learney/content-audit-corridas/`)",
    "content-audit": "Datos de content-audit (estaban en `content-audit/.content-audit/`)",
    "mongo-backups": "Backups de Mongo (estaban en `~/projects/learney/mongo-buckups/`)",
}


def primer_nivel(grupo, nombre):
    lista = os.path.join(ARCHIVO, grupo, nombre + ".lista.txt.zst")
    if not os.path.exists(lista):
        return []
    salida = subprocess.run(["zstd", "-dc", lista], capture_output=True, text=True).stdout
    cuenta = collections.Counter()
    for linea in salida.splitlines():
        partes = linea.split("/")
        if len(partes) < 2:
            continue
        cuenta[partes[1] + ("/" if len(partes) > 2 else "")] += 1
    return cuenta.most_common(12)


def main():
    filas = {}
    with open(os.path.join(ARCHIVO, "INDICE.tsv"), encoding="utf-8") as f:
        for linea in f:
            c = linea.rstrip("\n").split("\t")
            if len(c) == 8:
                filas[(c[1], c[2])] = c  # si se archivó dos veces, vale la última
    por_grupo = collections.defaultdict(list)
    for (grupo, _), c in sorted(filas.items()):
        por_grupo[grupo].append(c)

    total_mb = sum(int(c[4]) for c in filas.values())
    total_paquete = sum(int(c[5]) for c in filas.values())
    md = [
        "# Archivo de content-audit en Drive",
        "",
        f"{len(filas)} paquetes · {total_mb / 1024:.1f} GB en disco cuando se archivaron · "
        f"{total_paquete / 1024:.1f} GB empaquetados.",
        "",
        "Cada carpeta es un `<nombre>.tar.zst`, con su `<nombre>.lista.txt.zst` al lado (la lista de",
        "archivos, para buscar sin bajar el paquete). Para traer una de vuelta:",
        "",
        "    ~/projects/learney/content-audit/.claude/skills/archivo-en-drive/traer.sh <grupo> <nombre>",
        "",
        "**Las corridas contienen exámenes.** Quien construye o recalibra un juez no las lee, tampoco acá.",
        "",
    ]
    for grupo in ("corridas", "content-audit", "mongo-backups"):
        if grupo not in por_grupo:
            continue
        md += [f"## {TITULOS.get(grupo, grupo)}", "", "| Nombre | Archivos | En disco | Paquete | Archivado |", "|---|---:|---:|---:|---|"]
        for c in por_grupo[grupo]:
            md.append(f"| `{c[2]}` | {int(c[3]):,} | {int(c[4]):,} MB | {int(c[5]):,} MB | {c[0]} |".replace(",", "."))
        md.append("")
        for c in por_grupo[grupo]:
            dentro = primer_nivel(grupo, c[2])
            if not dentro:
                continue
            md.append(f"**`{c[2]}`** — estaba en `{c[7]}`  ")
            md.append("Adentro: " + ", ".join(f"`{n}` ({k})" if n.endswith("/") else f"`{n}`" for n, k in dentro))
            md.append("")
    with open(os.path.join(ARCHIVO, "INDICE.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(md) + "\n")
    print(f"INDICE.md: {len(filas)} paquetes, {total_mb / 1024:.1f} GB -> {total_paquete / 1024:.1f} GB")


if __name__ == "__main__":
    sys.exit(main())
