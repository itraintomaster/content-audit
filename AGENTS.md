# ContentAudit — guía de trabajo

ContentAudit es un proyecto Java 17, Maven multimódulo, organizado con límites hexagonales. El código bajo `src/main/java` y `src/test/java` se mantiene manualmente, aunque algunos archivos todavía conserven una anotación histórica `@Generated`.

## Estado de Sentinel

- Sentinel ya no gobierna ni regenera este repositorio.
- No ejecutar `sentinel generate`, `sentinel verify`, `sentinel report` ni aplicar patches de Sentinel.
- `sentinel.yaml`, `.sentinel/`, los snapshots y baselines son material histórico hasta completar su archivo o retiro.
- Las anotaciones `@Generated` de Sentinel son legado y no restringen la edición.
- `sentinel-agents` sigue siendo, temporalmente, una dependencia de runtime para ejecutar agentes y Codex. No confundirla con el generador retirado.

## Reglas de desarrollo

- Respetar los límites de módulos documentados en los `AGENTS.md` locales y en los POMs.
- Usar inyección por constructor para dependencias.
- Preservar las reglas de negocio y trazabilidad de `requirements/**/REQUIREMENT.md`; los `@Tag("F-…")` siguen siendo documentación útil.
- Escribir o ajustar tests junto con el cambio de comportamiento. No hace falta declararlos en `sentinel.yaml`.
- No borrar contratos, tests o requisitos sólo porque hayan sido generados originalmente.
- Preservar cambios ajenos presentes en el worktree.

## Build

- Maven no debe invocar Sentinel ni modificar archivos versionados.
- `mvn test` y `mvn verify` ejecutan el ciclo normal y liviano.
- JaCoCo y PIT quedan disponibles como herramientas explícitas; no se ejecutan automáticamente.
- En esta máquina, usar JDK 25 para las dependencias locales actuales, aunque el código compile con `source/target 17`.

## Procesos con modelos

- No ejecutar jueces, exámenes ni consultas reales sin presupuesto o autorización explícita.
- `codex-cli` con la sesión local de ChatGPT es el proveedor por omisión.
- El operador siempre puede elegir explícitamente otro proveedor y modelo.
- No hacer fallback silencioso entre proveedores.
- Registrar proveedor, modelo y versión efectivos en la procedencia.

## Presentación de resultados de jueces

- Mostrar primero los casos cuyo resultado difiere de lo esperado, antes de los puntajes, aciertos o resumen general.
- Incluir arriba de la misma lista una leyenda visible que explique en lenguaje simple cada estado mostrado y qué significan «esperado», «obtenido» y la flecha entre ambos. «Pendiente» debe distinguirse de aprobado, rechazado y todavía no evaluado.
- Identificar cada ejercicio y mostrar su frase, resultado esperado, resultado obtenido y motivos de ambos; separar naturalidad de calidad didáctica cuando corresponda.
- Explicitar la fuente de lo esperado. Una revisión editorial del asistente es una referencia de comparación, no una verdad humana certificada ni una medición de precisión.
- Informar también cuando no hay discrepancias. Si no existe una referencia esperada, indicarlo primero; no inventarla ni construirla a partir de la salida del juez.

## Corridas, datos archivados y backups: están en Drive

- Las corridas viejas de `~/projects/learney/content-audit-corridas/`, `.content-audit/_archivo-2026-09-29`, `.content-audit/backups` y los backups viejos de `~/projects/learney/mongo-buckups/` se sacaron del disco el 9/12/2026. No están perdidos: están empaquetados en Google Drive, en `Mi unidad/proyectos/ITTM/content-audit-archivo` (en la Mac: `~/Library/CloudStorage/GoogleDrive-josecullen8@gmail.com/Mi unidad/proyectos/ITTM/content-audit-archivo`).
- Si una carpeta que un documento nombra no existe, buscarla en el `INDICE.md` de esa carpeta y traerla con `.claude/skills/archivo-en-drive/traer.sh <grupo> <nombre>`. El procedimiento completo, también para archivar más, está en `.claude/skills/archivo-en-drive/SKILL.md`.
- Las corridas nuevas se siguen creando en `content-audit-corridas/`.
- Las corridas contienen exámenes: quien construye o recalibra un juez no las lee, tampoco en el archivo.
