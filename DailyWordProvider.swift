import Foundation
import CryptoKit

/// Her gün (yerel tarih temelinde) aynı kelimeyi üretir.
/// Deterministik: (Yıl-Ay-Gün + kelime uzunluğu) => SHA256 => index
final class DailyWordProvider {
    private let bank = WordBank()

    /// Bugünün kelimesi (veya verilen tarihin)
    func word(for mode: GameMode, on date: Date = Date()) -> String {
        let words = bank.allWords(for: mode)
        guard !words.isEmpty else { return String(repeating: "A", count: mode.rawValue) }

        let key = dailyKey(for: mode, date: date)
        let h = Self.hashToUInt64(key)
        let idx = Int(h % UInt64(words.count))
        return words[idx]
    }

    /// “2025-11-11-L5” gibi bir anahtar üretir
    func dailyKey(for mode: GameMode, date: Date) -> String {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month, .day], from: date)
        let y = comps.year ?? 2000
        let m = comps.month ?? 1
        let d = comps.day ?? 1
        return "\(y)-\(m)-\(d)-L\(mode.rawValue)"
    }

    /// SHA256'ın ilk 8 byte'ını UInt64'e çevirip index üretmek için kullanırız
    private static func hashToUInt64(_ s: String) -> UInt64 {
        let data = Data(s.utf8)
        let digest = SHA256.hash(data: data)
        let bytes = Array(digest)[0..<8]
        return bytes.enumerated().reduce(0 as UInt64) { acc, pair in
            acc | (UInt64(pair.element) << (8 * pair.offset))
        }
    }
}
