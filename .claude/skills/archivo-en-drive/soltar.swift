import Foundation
// Uso: soltar <carpeta>  -> le pide a macOS que suelte la copia local de cada archivo YA subido.
// No borra nada de la nube: el archivo sigue listado y se vuelve a bajar al abrirlo.
let raiz = URL(fileURLWithPath: CommandLine.arguments[1])
let claves: Set<URLResourceKey> = [.isRegularFileKey, .ubiquitousItemIsUploadedKey]
var sueltos = 0, saltados = 0, errores = 0
let e = FileManager.default.enumerator(at: raiz, includingPropertiesForKeys: Array(claves))!
for case let u as URL in e {
    guard let v = try? u.resourceValues(forKeys: claves), v.isRegularFile == true else { continue }
    if v.ubiquitousItemIsUploaded != true { saltados += 1; continue }
    do { try FileManager.default.evictUbiquitousItem(at: u); sueltos += 1 } catch { errores += 1; if errores <= 3 { print("error: \(u.lastPathComponent): \(error.localizedDescription)") } }
}
print("sueltos=\(sueltos) saltados_no_subidos=\(saltados) errores=\(errores)")
