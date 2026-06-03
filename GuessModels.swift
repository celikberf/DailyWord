import Foundation

/// Bir harfin durumunu ifade eder
enum LetterMark: Int {
    case correct   // Doğru harf, doğru konum (yeşil)
    case present   // Doğru harf, yanlış konum (sarı)
    case absent    // Yanlış harf (gri)
}

/// Tek bir harfin geri bildirimi
struct LetterFeedback: Identifiable {
    let id = UUID()
    let char: Character
    let mark: LetterMark
}

/// Bir tahmin satırının geri bildirimi
struct GuessFeedback: Identifiable {
    let id = UUID()
    let letters: [LetterFeedback]
}
