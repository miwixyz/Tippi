import AVFoundation
import FluidAudio
import Foundation
import Speech

// Rohtranskripte für den Satzzeichen-Prüfstand (2026-12-06).
//
//   satzzeichen-roh <ordner> <ausgabe.json> [--engines v3,ultra,apple]
//
// Jede `*.wav` im Ordner wird ohne jede Nachbearbeitung transkribiert:
//   v3 / ultra — Parakeet über FluidAudio, genau wie `parakeet-vergleich` (und Tippi)
//   apple      — Apples DictationTranscriber mit `.punctuation` (macOS 26+)
// Ausgabe: { "datei": { "v3": "…", "ultra": "…", "apple": "…" } }. Ausgewertet
// wird in `scripts/satzzeichen-pruefstand.py`. Fehlt ein Parakeet-Modell, wird
// die Engine übersprungen und das laut gesagt — geladen wird hier nichts.

let argumente = CommandLine.arguments
guard argumente.count >= 3 else {
    print("Aufruf: satzzeichen-roh <ordner> <ausgabe.json> [--engines v3,ultra,apple]")
    exit(2)
}
let ordner = URL(fileURLWithPath: argumente[1])
let ausgabe = URL(fileURLWithPath: argumente[2])
var engines = ["v3", "ultra", "apple"]
if let i = argumente.firstIndex(of: "--engines"), i + 1 < argumente.count {
    engines = argumente[i + 1].split(separator: ",").map(String.init)
}

let wavs = try FileManager.default.contentsOfDirectory(at: ordner, includingPropertiesForKeys: nil)
    .filter { $0.pathExtension.lowercased() == "wav" }
    .sorted { $0.lastPathComponent < $1.lastPathComponent }
guard !wavs.isEmpty else { print("✗ keine .wav in \(ordner.path)"); exit(1) }

var ergebnis: [String: [String: String]] = [:]
func merke(_ wav: URL, _ engine: String, _ text: String) {
    let name = wav.deletingPathExtension().lastPathComponent
    ergebnis[name, default: [:]][engine] = text.trimmingCharacters(in: .whitespacesAndNewlines)
}

func parakeet(_ version: AsrModelVersion, titel: String) async throws {
    let cache = AsrModels.defaultCacheDirectory(for: version)
    guard AsrModels.modelsExist(at: cache, version: version) else {
        print("⚠︎ Parakeet \(titel) nicht geladen (\(cache.path)) — übersprungen")
        return
    }
    let manager = AsrManager()
    try await manager.loadModels(try await AsrModels.downloadAndLoad(version: version))
    let konverter = AudioConverter()
    for wav in wavs {
        let audio = try konverter.resampleAudioFile(wav)
        var zustand = TdtDecoderState.make(decoderLayers: await manager.decoderLayerCount)
        let r = try await manager.transcribe(audio, decoderState: &zustand, language: .german)
        merke(wav, titel, r.text)
    }
    print("✓ Parakeet \(titel): \(wavs.count) Dateien")
}

@available(macOS 26.0, *)
func apple() async throws {
    let locale = Locale(identifier: "de_DE")
    func neuerTranscriber() -> DictationTranscriber {
        DictationTranscriber(locale: locale, contentHints: [], transcriptionOptions: [.punctuation],
                             reportingOptions: [], attributeOptions: [])
    }
    if let anfrage = try await AssetInventory.assetInstallationRequest(supporting: [neuerTranscriber()]) {
        print("… lade Apples Sprachmodell für Deutsch")
        try await anfrage.downloadAndInstall()
    }
    for wav in wavs {
        let transcriber = neuerTranscriber()
        let analyzer = SpeechAnalyzer(modules: [transcriber])
        let sammler = Task {
            var text = ""
            for try await r in transcriber.results where r.isFinal { text += String(r.text.characters) }
            return text
        }
        let datei = try AVAudioFile(forReading: wav)
        if let ende = try await analyzer.analyzeSequence(from: datei) {
            try await analyzer.finalizeAndFinish(through: ende)
        } else {
            await analyzer.cancelAndFinishNow()
        }
        merke(wav, "apple", try await sammler.value)
    }
    print("✓ Apple DictationTranscriber: \(wavs.count) Dateien")
}

for engine in engines {
    switch engine {
    case "v3": try await parakeet(.v3, titel: "v3")
    case "ultra": try await parakeet(.ultra, titel: "ultra")
    case "apple":
        if #available(macOS 26.0, *) { try await apple() } else { print("⚠︎ apple braucht macOS 26 — übersprungen") }
    default: print("⚠︎ unbekannte Engine \(engine) — übersprungen")
    }
}

let json = try JSONSerialization.data(withJSONObject: ergebnis, options: [.prettyPrinted, .sortedKeys])
try json.write(to: ausgabe)
print("→ \(ausgabe.path)")
