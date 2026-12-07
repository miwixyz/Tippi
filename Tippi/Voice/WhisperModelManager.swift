import CryptoKit
import Foundation

// MARK: - Model catalog

struct WhisperModel: Identifiable, Hashable {
    let id: String          // e.g. "base.en"
    let displayName: String // e.g. "Base (English)"
    let filename: String    // e.g. "ggml-base.en.bin"
    let sizeMB: Int
    let languages: String   // "English only" / "Multilingual"
    /// SHA-256 of the file at `revision` (Hugging Face LFS metadata, fetched
    /// 2026-11-17; `ggml-small.bin` cross-checked against an installed copy).
    let sha256: String

    /// Pinned commit instead of `main`: a moving branch could serve a
    /// different file than the one the checksum describes. The model is parsed
    /// by whisper.cpp's C++ loader, so an unverified file is untrusted input
    /// (audit 2026-11-17, finding 10).
    static let revision = "5359861c739e955e79d9a303bcbc70fb988958b1"

    var downloadURL: URL {
        URL(string: "https://huggingface.co/ggerganov/whisper.cpp/resolve/\(Self.revision)/\(filename)")!
    }

    /// Streams the file in 4 MB pieces — the models are up to ~490 MB.
    static func sha256Hex(of url: URL) -> String? {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? handle.close() }
        var hasher = SHA256()
        while let chunk = try? handle.read(upToCount: 4 * 1024 * 1024), !chunk.isEmpty {
            hasher.update(data: chunk)
        }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }

    var localURL: URL {
        WhisperConfig.appModelDirectory.appendingPathComponent(filename)
    }

    var isDownloaded: Bool {
        FileManager.default.fileExists(atPath: localURL.path)
    }

    /// The model whisper-cli runs with — the stored choice, else the auto-detected one.
    var isActive: Bool {
        isDownloaded && WhisperConfig.modelPath == localURL.path
    }

    // Spaltenausrichtung ist hier Absicht (Modelle zeilenweise vergleichbar).
    // swiftlint:disable comma colon
    static let catalog: [WhisperModel] = [
        WhisperModel(id: "tiny.en", displayName: "Tiny (English)",        filename: "ggml-tiny.en.bin",  sizeMB:  77,  languages: "English only",
                     sha256: "921e4cf8686fdd993dcd081a5da5b6c365bfde1162e72b08d75ac75289920b1f"),
        WhisperModel(id: "base.en",  displayName: "Base (English)",        filename: "ggml-base.en.bin",  sizeMB: 148,  languages: "English only",
                     sha256: "a03779c86df3323075f5e796cb2ce5029f00ec8869eee3fdfb897afe36c6d002"),
        WhisperModel(id: "base",     displayName: "Base (Multilingual)",   filename: "ggml-base.bin",     sizeMB: 148,  languages: "Multilingual",
                     sha256: "60ed5bc3dd14eea856493d334349b405782ddcaf0028d4b5df4088345fba2efe"),
        WhisperModel(id: "small.en", displayName: "Small (English)",       filename: "ggml-small.en.bin", sizeMB: 488,  languages: "English only",
                     sha256: "c6138d6d58ecc8322097e0f987c32f1be8bb0a18532a3f88f734d1bbf9c41e5d"),
        WhisperModel(id: "small",    displayName: "Small (Multilingual)",  filename: "ggml-small.bin",    sizeMB: 488,  languages: "Multilingual",
                     sha256: "1be3a9b2063867b937e64e2ec7483364a79917e157fa98c5d94b5c1fffea987b"),
        // 2026-12-07: q8_0 instead of q5_0 (574 MB) or full (1.6 GB) — q8 is near-lossless and
        // measured as fast as q5 here (10 synthetic German sentences, Mac mini M2 Pro: 1.38 s vs
        // 1.44 s per sentence incl. model load; Small 0.77 s, Parakeet v3 0.06 s). The synthetic
        // voice was too clean to separate them on accuracy (all 0.9 % WER): an option, not a default.
        WhisperModel(id: "large-v3-turbo", displayName: "Large v3 Turbo (Multilingual)",
                     filename: "ggml-large-v3-turbo-q8_0.bin",                    sizeMB: 874,  languages: "Multilingual",
                     sha256: "317eb69c11673c9de1e1f0d459b253999804ec71ac4c23c17ecf5fbe24e259a1"),
    ]
    // swiftlint:enable comma colon
}

// MARK: - Download manager

@MainActor
final class WhisperModelManager: NSObject, ObservableObject {
    @Published var downloadingModel: String? = nil   // model.id while downloading
    @Published var downloadProgress: Double  = 0     // 0…1
    @Published var downloadError: String?    = nil

    private var downloadTask: URLSessionDownloadTask?
    private var progressObservation: NSKeyValueObservation?
    private var destinationURL: URL?
    /// Bumped on every download() and cancel() so a stale (cancelled/superseded)
    /// completion handler can detect it no longer owns the manager state and bail
    /// instead of clobbering a newer download.
    private var downloadGeneration = 0

    func download(_ model: WhisperModel) {
        guard downloadingModel == nil else { return }

        let fm = FileManager()
        try? fm.createDirectory(at: WhisperConfig.appModelDirectory,
                                withIntermediateDirectories: true)

        downloadGeneration &+= 1
        let generation = downloadGeneration
        downloadingModel = model.id
        downloadProgress = 0
        downloadError = nil
        destinationURL = model.localURL

        let task = URLSession.shared.downloadTask(with: model.downloadURL) { [weak self] tempURL, response, error in
            // URLSession only guarantees the temp file until this handler
            // returns — stage it synchronously before hopping to the MainActor.
            var stagedURL: URL?
            if let tempURL {
                let staging = FileManager.default.temporaryDirectory
                    .appendingPathComponent("tippi-model-\(UUID().uuidString).tmp")
                if (try? FileManager.default.moveItem(at: tempURL, to: staging)) != nil {
                    stagedURL = staging
                }
            }
            let staged = stagedURL
            // Hashed here, off the main thread (several seconds for ~490 MB).
            // Only for a 200 answer — an error page keeps its HTTP message below.
            let isOK = (response as? HTTPURLResponse)?.statusCode == 200
            let checksumError: Error? = staged.flatMap { file in
                isOK && WhisperModel.sha256Hex(of: file) != model.sha256 ? ChecksumMismatch() : nil
            }
            let failure = error ?? checksumError

            Task { @MainActor [weak self] in
                guard let self else {
                    if let staged { try? FileManager.default.removeItem(at: staged) }
                    return
                }
                // A completion from a cancelled/superseded download must not touch
                // current state — otherwise it clears a newer download's marker
                // and lets two downloads race on the shared destinationURL.
                guard self.downloadGeneration == generation else {
                    if let staged { try? FileManager.default.removeItem(at: staged) }
                    return
                }
                self.downloadingModel = nil
                self.downloadProgress = 0

                if let error = failure {
                    if let staged { try? FileManager.default.removeItem(at: staged) }
                    // A user-initiated cancel is not an error worth surfacing.
                    if (error as NSError).code != NSURLErrorCancelled {
                        self.downloadError = error.localizedDescription
                    }
                    return
                }

                // Guard against CDN error pages returned as HTTP 200 HTML
                if let http = response as? HTTPURLResponse, http.statusCode != 200 {
                    if let staged { try? FileManager.default.removeItem(at: staged) }
                    self.downloadError = "Download failed: server returned HTTP \(http.statusCode). Try again later."
                    return
                }

                guard let staged,
                      let dest = self.destinationURL else { return }

                do {
                    let localFM = FileManager()
                    if localFM.fileExists(atPath: dest.path) {
                        try localFM.removeItem(at: dest)
                    }
                    try localFM.moveItem(at: staged, to: dest)

                    // Sanity-check: real models start at ~77 MB; anything smaller is an error page
                    let attrs = try localFM.attributesOfItem(atPath: dest.path)
                    if let size = attrs[.size] as? Int64, size < 10_000_000 {
                        try? localFM.removeItem(at: dest)
                        self.downloadError = "Download failed: file too small (\(size / 1024) KB). Check your network connection and try again."
                        return
                    }

                    // Make the downloaded model the active model explicitly.
                    WhisperConfig.modelPath = model.localURL.path
                    // The dictation hotkey is registered only while a model
                    // exists. Here, not in the settings row: the row may be gone
                    // (tab switched, window closed) by the time a multi-minute
                    // download finishes (review 2026-09-27).
                    AppDelegate.shared?.restartDictationHotkey()
                } catch {
                    self.downloadError = error.localizedDescription
                }
            }
        }

        // Track progress via observation, retained as a property for the
        // download's lifetime (stable storage instead of a string-keyed
        // associated object).
        progressObservation = task.progress.observe(\.fractionCompleted) { [weak self] progress, _ in
            Task { @MainActor [weak self] in
                self?.downloadProgress = progress.fractionCompleted
            }
        }

        downloadTask = task
        task.resume()
    }

    func cancel() {
        // Invalidate any in-flight completion so its late MainActor hop can't
        // reset downloadingModel after a new download has already started.
        downloadGeneration &+= 1
        downloadTask?.cancel()
        downloadTask = nil
        progressObservation = nil
        downloadingModel = nil
        downloadProgress = 0
    }

    func delete(_ model: WhisperModel) {
        // Cancel an in-flight download of this exact model first — otherwise the
        // completion handler would write the file back right after we delete it.
        if downloadingModel == model.id {
            cancel()
        }
        let wasActive = WhisperConfig.modelPath == model.localURL.path
        try? FileManager.default.removeItem(at: model.localURL)
        // Clear a stored path pointing at the deleted file so the config
        // falls back to auto-detecting any other installed model.
        if wasActive {
            WhisperConfig.modelPath = ""
        }
        // Last model gone → the hotkey must unregister (audit 2026-09-27).
        AppDelegate.shared?.restartDictationHotkey()
    }
}

/// The download is not the file the catalog describes (audit 2026-11-17, finding 10).
struct ChecksumMismatch: LocalizedError {
    var errorDescription: String? {
        "Download failed: the file does not match the expected checksum. Try again later."
    }
}
