import Foundation
import AVFoundation

/// 用一段静音音频保持 AVAudioSession 活跃，从而在锁屏后台也能收到 Darwin 通知。
/// 探针需要验证「后台锁屏时是否还能收到事件」，所以必须保活。
final class SilentAudioKeepAlive {
    static let shared = SilentAudioKeepAlive()

    private var player: AVAudioPlayer?

    func start() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            player = try AVAudioPlayer(data: Self.silenceWavData(), fileTypeHint: "wav")
            player?.numberOfLoops = -1
            player?.volume = 0
            player?.prepareToPlay()
            player?.play()
        } catch {
            // 保活失败不影响前台监听
        }
    }

    func stop() {
        player?.stop()
        player = nil
        try? AVAudioSession.sharedInstance().setActive(false)
    }

    /// 1 秒静音 WAV（44.1kHz 单声道 16bit）
    private static func silenceWavData() -> Data {
        let sampleRate = 44100
        let dataSize = sampleRate * 2
        var d = Data()
        d.append(contentsOf: "RIFF".utf8)
        d.append(contentsOf: UInt32(36 + dataSize).leBytes)
        d.append(contentsOf: "WAVE".utf8)
        d.append(contentsOf: "fmt ".utf8)
        d.append(contentsOf: UInt32(16).leBytes)
        d.append(contentsOf: UInt16(1).leBytes)            // PCM
        d.append(contentsOf: UInt16(1).leBytes)            // mono
        d.append(contentsOf: UInt32(sampleRate).leBytes)
        d.append(contentsOf: UInt32(sampleRate * 2).leBytes)
        d.append(contentsOf: UInt16(2).leBytes)            // block align
        d.append(contentsOf: UInt16(16).leBytes)           // bits
        d.append(contentsOf: "data".utf8)
        d.append(contentsOf: UInt32(dataSize).leBytes)
        d.append(Data(repeating: 0, count: dataSize))
        return d
    }
}

private extension FixedWidthInteger {
    var leBytes: [UInt8] {
        var v = self.littleEndian
        return withUnsafeBytes(of: &v) { Array($0) }
    }
}
