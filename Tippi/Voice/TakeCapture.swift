import CoreAudio
import Foundation

/// How a take started — a measuring point for dictations that lose their first
/// word (export 14.12.2026: about one in eight raw transcripts begins mid-sentence,
/// up from ~3 % before 09.11.). Stored with the dictation's history entry
/// (`capture` column) so an export shows whether those takes started late,
/// began with digital silence (Bluetooth switching to headset mode) or came
/// from a particular microphone. Diagnosis only: nothing in Tippi acts on it.
struct TakeCapture: Equatable {
    /// The WAV this measurement belongs to — the recorder is shared, so the
    /// caller checks it is reading its own take.
    let url: URL
    /// From the request to record (hotkey) to the first audio delivery.
    let startMs: Int?
    /// Exact-zero samples at the start of the take: audio the device delivered
    /// but did not hear (headset-mode switch, device still waking up).
    let leadingSilenceMs: Int
    /// The default input device when the take started.
    let device: InputDeviceInfo?

    /// One short line for the history export, e.g.
    /// `start=182ms stille=0ms gerät=Bluetooth: AirPods Pro`.
    var summary: String {
        let start = startMs.map { "\($0)ms" } ?? "?"
        let gear = device.map { "\($0.transport): \($0.name)" } ?? "?"
        return "start=\(start) stille=\(leadingSilenceMs)ms gerät=\(gear)"
    }

    /// Samples below this are "nothing arrived", not a quiet room: a running
    /// microphone's noise floor is around 1e-4…1e-3, a muted/switching one
    /// delivers exact zeros.
    static let silenceThreshold: Float = 1e-6

    /// Length of the run of (near) exact-zero samples at the start, in ms at
    /// `sampleRate`.
    static func leadingSilenceMs(_ samples: [Float], sampleRate: Double = AudioCapture.sampleRate) -> Int {
        let silent = samples.firstIndex { abs($0) > silenceThreshold } ?? samples.count
        return Int((Double(silent) / sampleRate * 1000).rounded())
    }
}

/// Name and connection type of an input device, read from Core Audio.
struct InputDeviceInfo: Equatable {
    let name: String
    /// "Built-in", "Bluetooth", "USB", "Virtual", "Aggregate" or "Other".
    let transport: String

    /// The current default input device, or `nil` if Core Audio has none.
    static func currentDefault() -> InputDeviceInfo? {
        var deviceID = AudioDeviceID(0)
        guard read(AudioObjectID(kAudioObjectSystemObject), kAudioHardwarePropertyDefaultInputDevice, into: &deviceID),
              deviceID != 0 else { return nil }
        var cfName: Unmanaged<CFString>?
        let name = read(deviceID, kAudioObjectPropertyName, into: &cfName)
            ? (cfName?.takeRetainedValue() as String?) ?? "?" : "?"
        var transport: UInt32 = 0
        _ = read(deviceID, kAudioDevicePropertyTransportType, into: &transport)
        return InputDeviceInfo(name: name, transport: transportName(transport))
    }

    static func transportName(_ type: UInt32) -> String {
        switch type {
        case kAudioDeviceTransportTypeBuiltIn: return "Built-in"
        case kAudioDeviceTransportTypeBluetooth, kAudioDeviceTransportTypeBluetoothLE: return "Bluetooth"
        case kAudioDeviceTransportTypeUSB: return "USB"
        case kAudioDeviceTransportTypeVirtual: return "Virtual"
        case kAudioDeviceTransportTypeAggregate: return "Aggregate"
        default: return "Other"
        }
    }

    private static func read<T>(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector, into value: inout T) -> Bool {
        var address = AudioObjectPropertyAddress(mSelector: selector,
                                                 mScope: kAudioObjectPropertyScopeGlobal,
                                                 mElement: kAudioObjectPropertyElementMain)
        var size = UInt32(MemoryLayout<T>.size)
        return AudioObjectGetPropertyData(object, &address, 0, nil, &size, &value) == noErr
    }
}

/// The capture line of the dictation being processed. Set around the
/// transcription task in `DictationController.beginTranscription`; the history
/// writes deep in the cleanup paths read it instead of threading a parameter
/// through every exit. `nil` outside a dictation (popup mic, translate).
enum DictationCapture {
    @TaskLocal static var current: String?
}
