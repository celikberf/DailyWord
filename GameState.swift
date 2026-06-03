import Foundation
import Combine

final class GameState: ObservableObject {
    
    
    @Published var guesses: [GuessFeedback] = []
    @Published var currentInput: String = ""
    @Published var isFinished: Bool = false
    @Published var isWin: Bool = false
    @Published var lastError: UIError?

    private var timer: Timer?

    private func udKey(_ tail: String) -> String {
        "DWG_\(mode.rawValue)_\(tail)" // ör: DWG_5_dayKey
    }

    let mode: GameMode
    private let provider = DailyWordProvider()
    private let bank = WordBank()
    private(set) var answer: String
    

    init(mode: GameMode) {
        
        self.mode = mode
        // Günün kelimesini çek
        self.answer = provider.word(for: mode)
        loadPersisted()                // Bugünün kayıtlarını yükle
        scheduleMidnightResetTimer()   // 00:00'da otomatik reset
    }

    /// Kullanıcı tahmin gönderdiğinde çağır
    func submitGuess() {
        guard !isFinished else { return }

        let upper = currentInput
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased(with: Locale(identifier: "tr_TR"))

        guard upper.count == mode.rawValue else {
            lastError = UIError(message: "Kelime \(mode.rawValue) harf olmalı.")
            return
        }
        guard bank.isValid(upper, for: mode) else {
            lastError = UIError(message: "Bu kelime sözlükte yok.")
            return
        }

        let fb = evaluate(guess: upper, answer: answer)
        guesses.append(fb)
        currentInput = ""

        if upper == answer {
            isFinished = true
            isWin = true
        } else if guesses.count >= mode.maxTries {
            isFinished = true
            isWin = false
        }

        persist() // 7. adımda eklediğimiz kayıt
    }

    /// Wordle benzeri: önce doğru konumları işaretle, sonra yanlış-yer doğru-harfleri
    private func evaluate(guess: String, answer: String) -> GuessFeedback {
        let g = Array(guess)
        var a = Array(answer)

        var marks = Array(repeating: LetterMark.absent, count: g.count)

        // 1) Doğru konumlar
        for i in g.indices {
            if g[i] == a[i] {
                marks[i] = .correct
                a[i] = "*" // tüket
            }
        }

        // 2) Doğru harf yanlış konum
        for i in g.indices where marks[i] == .absent {
            if let idx = a.firstIndex(of: g[i]) {
                marks[i] = .present
                a[idx] = "*" // tüket
            }
        }

        let letters = zip(g, marks).map { LetterFeedback(char: $0.0, mark: $0.1) }
        return GuessFeedback(letters: letters)
    }
    
    // MARK: - Persistence
    private func persist() {
        let key = provider.dailyKey(for: mode, date: Date())
        UserDefaults.standard.set(key, forKey: udKey("dayKey"))

        // Tahminleri string olarak sakla (örn: ["KEDİL", "KÖPRÜ"])
        let rawGuesses = guesses.map { $0.letters.map { String($0.char) }.joined() }
        UserDefaults.standard.set(rawGuesses, forKey: udKey("guesses"))

        UserDefaults.standard.set(isFinished, forKey: udKey("finished"))
        UserDefaults.standard.set(isWin, forKey: udKey("win"))
    }

    private func loadPersisted() {
        let todayKey = provider.dailyKey(for: mode, date: Date())
        let lastKey = UserDefaults.standard.string(forKey: udKey("dayKey"))

        if lastKey == todayKey {
            // Bugünün verileri var → geri yükle
            let rawGuesses = (UserDefaults.standard.array(forKey: udKey("guesses")) as? [String]) ?? []
            self.guesses = rawGuesses.map { evaluate(guess: $0, answer: provider.word(for: mode)) }
            self.isFinished = UserDefaults.standard.bool(forKey: udKey("finished"))
            self.isWin = UserDefaults.standard.bool(forKey: udKey("win"))
            self.answer = provider.word(for: mode)
        } else {
            // İlk kez açıldı veya gün değişmiş → referans anahtarı yaz
            persist()
        }
    }

    func resetForTodayIfNeeded() {
        let todayKey = provider.dailyKey(for: mode, date: Date())
        let lastKey = UserDefaults.standard.string(forKey: udKey("dayKey"))

        if lastKey != todayKey {
            self.answer = provider.word(for: mode)
            self.guesses = []
            self.currentInput = ""
            self.isFinished = false
            self.isWin = false
            persist()
        }
    }

    // MARK: - Midnight Reset
    private func scheduleMidnightResetTimer() {
        timer?.invalidate()
        let now = Date()
        let cal = Calendar.current
        if let midnight = cal.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 0, second: 0),
            matchingPolicy: .nextTime
        ) {
            let interval = midnight.timeIntervalSince(now)
            timer = Timer.scheduledTimer(withTimeInterval: max(1, interval), repeats: false) { [weak self] _ in
                self?.resetForTodayIfNeeded()
                self?.scheduleMidnightResetTimer() // ertesi günü ayarla
            }
        }
        persist()
    }

}

