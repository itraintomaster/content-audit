import Foundation
// Uso: swift subido.swift <carpeta>  -> cuenta cuántos archivos ya están subidos a la nube.
let raiz = URL(fileURLWithPath: CommandLine.arguments[1])
let claves: Set<URLResourceKey> = [.isRegularFileKey, .ubiquitousItemIsUploadedKey, .ubiquitousItemIsUploadingKey, .fileSizeKey]
var subidos = 0, pendientes = 0, sinDato = 0, bytesPend = 0
var muestra: [String] = []
let e = FileManager.default.enumerator(at: raiz, includingPropertiesForKeys: Array(claves))!
for case let u as URL in e {
    guard let v = try? u.resourceValues(forKeys: claves), v.isRegularFile == true else { continue }
    if u.lastPathComponent.hasPrefix(".") { continue }
    if let s = v.ubiquitousItemIsUploaded { if s { subidos += 1 } else { pendientes += 1; bytesPend += v.fileSize ?? 0; if muestra.count < 5 { muestra.append(u.lastPathComponent) } } }
    else { sinDato += 1 }
}
print("subidos=\(subidos) pendientes=\(pendientes) sin_dato=\(sinDato) gb_pendientes=\(String(format: "%.1f", Double(bytesPend)/1073741824))")
for m in muestra { print("  pendiente: \(m)") }
