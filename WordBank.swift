import Foundation

final class WordBank {
    // Demo listeler (JSON bulunamazsa)
    private let demo4 = ["KEDI", "ÇAYI", "IŞIK", "GÜLÜ", "AŞIK", "BÜFE", "ŞARK", "YÜZE", "TÜRK", "ÖĞÜT"]
    private let demo5 = ["RENKL", "KAVUN", "BÜYÜK", "KÜÇÜK", "GÜZEL", "ÇİÇEK", "ŞEKER", "GÖLGE", "DÜNYA", "IŞILD"]
    private let demo6 = ["KÖPRÜS", "BAHÇEN", "SÖZLÜK", "ÇİZGİS", "YÜREĞİ", "TARLAL", "GÖZLÜK", "RÜYADA", "KÜTÜPH", "YAZICI"]
    private let demo7 = ["KEDİLER", "KÜTÜPH", "GÜNEŞİN", "ÇİÇEKLE", "BAHARDA", "YÜREKLE", "ÖĞRETM", "DOSTLUK", "KÖPEKLE", "TARLADA"]

    // ✅ Tüm WordBank örnekleri arasında paylaşılan önbellek
    private static var cache: [Int: [String]] = [:]  // mode.rawValue -> words (UPPER, filtreli)

    /// İlgili moda ait tüm kelimeleri döndürür (ÖNCE cache, sonra JSON, yoksa demo)
    func allWords(for mode: GameMode) -> [String] {
        if let cached = Self.cache[mode.rawValue] {
            return cached
        }
        if var arr = loadJSONArray(named: "words\(mode.rawValue)") {
            // Türkçe büyük harf + uzunluk filtresi
            let upper = arr.map { $0.uppercased(with: Locale(identifier: "tr_TR")) }
            let filtered = upper.filter { $0.count == mode.rawValue }
            Self.cache[mode.rawValue] = filtered
            return filtered
        }
        // demo'ya düş
        switch mode {
        case .four:  return demo4
        case .five:  return demo5
        case .six:   return demo6
        case .seven: return demo7
        }
    }

    /// Kelime sözlükte var mı? (allWords zaten UPPER döndüğü için ayrıca upcase’lemeye gerek yok)
    func isValid(_ word: String, for mode: GameMode) -> Bool {
        let upper = word.uppercased(with: Locale(identifier: "tr_TR"))
        return allWords(for: mode).contains(upper)
    }

    /// Bundle içinden [String] JSON okur (ör: words5.json)
    private func loadJSONArray(named name: String) -> [String]? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else { return nil }
        do {
            let data = try Data(contentsOf: url) // senkron, ama sadece 1 kez + cache
            return try JSONDecoder().decode([String].self, from: data)
        } catch {
            #if DEBUG
            print("❌ JSON okuma/çözme hatası:", name, error)
            #endif
            return nil
        }
    }

    // ✅ Uygulama açılır açılmaz tüm sözlükleri arka planda ısıt
    static func warmUpAll() {
        DispatchQueue.global(qos: .userInitiated).async {
            // Sıcak cache: bir kez çağırmak yeter
            _ = WordBank().allWords(for: .four)
            _ = WordBank().allWords(for: .five)
            _ = WordBank().allWords(for: .six)
            _ = WordBank().allWords(for: .seven)
        }
    }
}
