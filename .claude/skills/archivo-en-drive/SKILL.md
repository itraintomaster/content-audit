---
name: archivo-en-drive
description: Dónde están las corridas viejas, los datos archivados y los backups de content-audit que ya no viven en el disco, y cómo traerlos o guardar más. Usar cuando falta una carpeta de `content-audit-corridas/`, de `.content-audit/_archivo-*`, de `.content-audit/backups` o de `mongo-buckups/`; cuando un documento nombra una corrida que no está; cuando hay que "traer la corrida X", "buscar en una corrida vieja", "restaurar un backup"; y cuando hay que liberar disco archivando corridas ("archivá las corridas", "pasá esto a Drive").
---

# Archivo de content-audit en Drive

Las corridas viejas, los datos archivados y los backups se sacaron del disco el 9/12/2026 porque
ocupaban decenas de GB. Están en Google Drive, empaquetados, y se bajan cuando hacen falta.
**Si una carpeta que un documento nombra no existe en el disco, no está perdida: está acá.**

```
ARCHIVO="$(ls -d "$HOME"/Library/CloudStorage/GoogleDrive-*/"Mi unidad"/proyectos/ITTM | head -1)/content-audit-archivo"
```

(En Drive: `Mi unidad / proyectos / ITTM / content-audit-archivo`. Se puede cambiar con la variable
`CONTENT_AUDIT_ARCHIVO`.)

| Grupo | Qué tiene | Dónde estaba |
|---|---|---|
| `corridas/` | una corrida por paquete | `~/projects/learney/content-audit-corridas/<nombre>/` |
| `content-audit/` | `_archivo-2026-09-29` y `backups` | `content-audit/.content-audit/` |
| `mongo-backups/` | un backup por paquete | `~/projects/learney/mongo-buckups/<nombre>/` |

Cada carpeta es un `<nombre>.tar.zst` con su `<nombre>.lista.txt.zst` al lado.

## Qué sigue en el disco

No todo se archivó. Lo que se usa sigue en su lugar: `.content-audit/campaigns`, `.sentinel/runs`,
`analysis/`, la corrida `2026-11-11-contenido-que-no-va`, `parches/` y los backups de Mongo de
noviembre en adelante. **Las corridas nuevas se siguen creando en `content-audit-corridas/`**, como
dice TRASPASO.md; se archivan cuando dejan de usarse.

## La regla de los exámenes vale también acá

Las corridas contienen exámenes. Quien construye o recalibra un juez **no lee** las corridas, ni en
el disco ni en el archivo, ni sus listas. Es la misma regla de TRASPASO.md.

## Buscar

1. **Qué hay:** `"$ARCHIVO/INDICE.md"` — cada paquete con fecha, tamaño, ruta original y lo que
   tiene en el primer nivel. `INDICE.tsv` es lo mismo para una máquina.
2. **Un archivo puntual, sin bajar el paquete:**

   ```bash
   zstd -dc "$ARCHIVO/corridas/2026-10-06-evaluacion-ampliada-v1.lista.txt.zst" | grep correr.sh
   # en todas a la vez:
   for l in "$ARCHIVO"/corridas/*.lista.txt.zst; do zstd -dc "$l" | grep -H --label="$(basename "$l")" medir_v2.py; done
   ```

## Traer

```bash
.claude/skills/archivo-en-drive/traer.sh corridas 2026-10-03-duplicados-v2
```

La deja donde estaba (la ruta original está en el índice) y no pisa nada: si ya existe, frena. Con
un tercer argumento la desempaqueta en otra carpeta. Drive baja el paquete solo al leerlo; los más
grandes pesan varios GB y tardan.

Un solo archivo, sin desempaquetar todo:

```bash
zstd -dc "$ARCHIVO/corridas/<nombre>.tar.zst" | tar -xf - -C /tmp '<nombre>/ruta/al/archivo'
```

Varias corridas se compilaron «sin install» y la app vieja llama al `audit-cli.sh` de la carpeta de
la tanda: si algo deja de andar porque buscaba una carpeta de corridas, se la trae y listo.

## Guardar más

```bash
.claude/skills/archivo-en-drive/archivar.sh ~/projects/learney/content-audit-corridas/<nombre> corridas
python3 .claude/skills/archivo-en-drive/indice.py
```

`archivar.sh` empaqueta, comprueba que el paquete tenga la misma cantidad de archivos que la carpeta,
guarda la lista y anota la fila en `INDICE.tsv`. **No borra el original.** Necesita `zstd` en el PATH.

Antes de borrar el original, los tres pasos, en este orden:

1. Que Drive haya terminado de subir. El paquete recién escrito está sólo en esta Mac hasta entonces:

   ```bash
   swift .claude/skills/archivo-en-drive/subido.swift "$ARCHIVO"   # tiene que decir pendientes=0
   ```

2. Borrar la carpeta original. Borrar es de José: se le pregunta antes.
3. Soltar la copia local del paquete, que si no sigue ocupando disco aunque esté en la nube:

   ```bash
   swift .claude/skills/archivo-en-drive/soltar.swift "$ARCHIVO"
   ```

   No borra nada de Drive: el archivo sigue listado y se vuelve a bajar al abrirlo. Los índices
   también se sueltan; se bajan solos al leerlos.

## Qué no va al archivo

Código, requisitos, briefs y todo lo que git ya guarda. Tampoco lo que una sesión está usando: una
corrida en curso se archiva cuando termina.
