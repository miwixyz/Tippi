import CoreAudio
import SQLite3
import XCTest
@testable import Tippi

/// Measuring point for dictations that lose their first word (14.12.2026).
final class TakeCaptureTests: XCTestCase {

    func testLeadingSilenceCountsOnlyExactZerosAtTheStart() {
        let rate = AudioCapture.sampleRate
        let zeros = [Float](repeating: 0, count: Int(rate * 0.25))          // 250 ms nothing
        let noise = [Float](repeating: 0.0005, count: Int(rate * 0.1))      // quiet room
        XCTAssertEqual(TakeCapture.leadingSilenceMs(zeros + noise + zeros), 250)
        XCTAssertEqual(TakeCapture.leadingSilenceMs(noise + zeros), 0, "a quiet room is not silence")
        XCTAssertEqual(TakeCapture.leadingSilenceMs(zeros), 250, "all silent: the whole take")
        XCTAssertEqual(TakeCapture.leadingSilenceMs([]), 0)
    }

    func testSummaryIsOneReadableLine() {
        let url = URL(fileURLWithPath: "/tmp/x.wav")
        let full = TakeCapture(url: url, startMs: 182, leadingSilenceMs: 40,
                               device: InputDeviceInfo(name: "AirPods Pro", transport: "Bluetooth"))
        XCTAssertEqual(full.summary, "start=182ms stille=40ms gerät=Bluetooth: AirPods Pro")
        let unknown = TakeCapture(url: url, startMs: nil, leadingSilenceMs: 0, device: nil)
        XCTAssertEqual(unknown.summary, "start=? stille=0ms gerät=?")
    }

    func testTransportNames() {
        XCTAssertEqual(InputDeviceInfo.transportName(kAudioDeviceTransportTypeBuiltIn), "Built-in")
        XCTAssertEqual(InputDeviceInfo.transportName(kAudioDeviceTransportTypeBluetooth), "Bluetooth")
        XCTAssertEqual(InputDeviceInfo.transportName(kAudioDeviceTransportTypeBluetoothLE), "Bluetooth")
        XCTAssertEqual(InputDeviceInfo.transportName(kAudioDeviceTransportTypeUSB), "USB")
        XCTAssertEqual(InputDeviceInfo.transportName(0), "Other")
    }

    /// The history writes sit in the cleanup paths, some behind child tasks
    /// (polish deadline): the value must reach them, and nothing outside.
    func testCaptureReachesChildTasksAndEndsWithTheScope() async {
        XCTAssertNil(DictationCapture.current)
        await DictationCapture.$current.withValue("start=1ms") {
            let inChild = await Task { DictationCapture.current }.value
            let inGroup = await withTaskGroup(of: String?.self) { group in
                group.addTask { DictationCapture.current }
                return await group.next() ?? nil
            }
            XCTAssertEqual(inChild, "start=1ms")
            XCTAssertEqual(inGroup, "start=1ms")
        }
        XCTAssertNil(DictationCapture.current)
    }

    func testSampleStoreRemembersTheFirstDelivery() {
        let store = SampleStore()
        XCTAssertNil(store.firstDeliveryAt)
        let before = Date()
        store.append([0.1, 0.2])
        let first = store.firstDeliveryAt
        XCTAssertNotNil(first)
        XCTAssertGreaterThanOrEqual(first!, before)
        store.append([0.3])
        XCTAssertEqual(store.firstDeliveryAt, first, "later deliveries keep the first time")
    }

    /// A history database from before 2.58 gets the `capture` column and keeps its rows.
    func testOldHistoryDatabaseGainsCaptureColumn() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let path = dir.appendingPathComponent("history.db").path

        // The v1 schema exactly as 2.57 created it, with GRDB's migration record.
        try sqlite(path, """
            CREATE TABLE history (id INTEGER PRIMARY KEY AUTOINCREMENT, timestamp DOUBLE NOT NULL,
              app_name TEXT NOT NULL, prompt_title TEXT NOT NULL, provider TEXT NOT NULL, model TEXT,
              language TEXT, latency_ms INTEGER NOT NULL, input_sealed BLOB NOT NULL, output_sealed BLOB NOT NULL);
            CREATE INDEX idx_history_timestamp ON history(timestamp);
            CREATE TABLE grdb_migrations (identifier TEXT NOT NULL PRIMARY KEY);
            INSERT INTO grdb_migrations VALUES ('v1');
            INSERT INTO history (timestamp, app_name, prompt_title, provider, latency_ms, input_sealed, output_sealed)
              VALUES (1, 'Dictation', 'Dictation unpolished', 'too-short', 0, x'00', x'00');
            """)

        let store = HistoryStore(databaseURL: URL(fileURLWithPath: path))
        XCTAssertEqual(try store.count(), 1, "existing rows survive the migration")
        // Fails with "no such column" if the migration did not run.
        try sqlite(path, "SELECT capture FROM history;")
    }

    /// Runs SQL on a database file with the system SQLite (GRDB is the app's, not the tests').
    private func sqlite(_ path: String, _ sql: String) throws {
        var db: OpaquePointer?
        guard sqlite3_open(path, &db) == SQLITE_OK else { throw NSError(domain: "sqlite", code: 1) }
        defer { sqlite3_close(db) }
        var err: UnsafeMutablePointer<CChar>?
        guard sqlite3_exec(db, sql, nil, nil, &err) == SQLITE_OK else {
            let message = err.map { String(cString: $0) } ?? "?"
            sqlite3_free(err)
            throw NSError(domain: "sqlite", code: 2, userInfo: [NSLocalizedDescriptionKey: message])
        }
    }
}
