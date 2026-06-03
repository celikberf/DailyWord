import SwiftUI

struct GameBoardView: View {
    let mode: GameMode

    @StateObject private var state: GameState
    @FocusState private var typing: Bool        // klavye odağı
    @State private var internalDraft: String = "" // yazarken geçici metin
    @StateObject private var adManager = HintAdManager()
    @State private var revealedHintIndices: Set<Int> = []

    
    /// Cevaptan, henüz bulunmamış/yeri kesinleşmemiş ve ipucuyla da açılmamış
    /// bir index seçer; o harfi aktif satıra yazar ve indexi işaretler.
    private func revealRandomLetter() {
        let answer = Array(state.answer.uppercased(with: Locale(identifier: "tr_TR")))
        let L = mode.rawValue

        var correctIndices = Set<Int>()
        for guess in state.guesses {
            for (idx, letter) in guess.letters.enumerated() where letter.mark == .correct {
                correctIndices.insert(idx)
            }
        }

        let current = Array(state.currentInput.padding(toLength: L, withPad: " ", startingAt: 0))
        var alreadyTypedIndices = Set<Int>()
        for i in 0..<L {
            if i < current.count, current[i] == answer[i] {
                alreadyTypedIndices.insert(i)
            }
        }

        let all = Set(0..<L)
        let blocked = correctIndices
            .union(alreadyTypedIndices)
            .union(revealedHintIndices)

        let candidates = Array(all.subtracting(blocked))
        guard let revealIndex = candidates.randomElement() else { return }

        var filled = current
        if revealIndex < filled.count {
            filled[revealIndex] = answer[revealIndex]
        }
        let str = String(filled).trimmingCharacters(in: .whitespaces)
        state.currentInput = str
        revealedHintIndices.insert(revealIndex)
    }



    init(mode: GameMode) {
        self.mode = mode
        _state = StateObject(wrappedValue: GameState(mode: mode))
    }

    var body: some View {
        ZStack {
            AppBackground()

            VStack(spacing: 16) {

                // GRID – aktif satırda yazdıklarını gösteriyoruz
                GridView(
                    feedbacks: state.guesses,
                    wordLength: mode.rawValue,
                    maxTries: mode.maxTries,
                    currentInput: state.currentInput
                )
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .contentShape(Rectangle())
                .highPriorityGesture(
                    TapGesture().onEnded { typing = true }
                )

               
                Button {
                    if adManager.availableHints > 0 {
                        // Hak var → kullan ve harfi ver
                        adManager.availableHints -= 1
                        revealRandomLetter()
                    } else {
                        // Hak yok → gerçek rewarded reklam göster
                        if let root = UIApplication.shared.connectedScenes
                            .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
                            .first?.rootViewController {

                            adManager.showAd(from: root) { completed in
                                // availableHints zaten +1 oldu, ekstra gerek yok
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: adManager.availableHints > 0 ? "lightbulb.fill" : "play.rectangle.on.rectangle")
                        Text(adManager.availableHints > 0 ? "İpucu Kullan" : "Reklam İzle • İpucu Kazan")
                            .fontWeight(.semibold)
                        if adManager.availableHints > 0 {
                            Text("\(adManager.availableHints)")
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.white.opacity(0.2)))
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 14).fill(.ultraThinMaterial))
                }
                .buttonStyle(.plain)
                .padding(.top, 8)
                .disabled(state.isFinished)
                .opacity(state.isFinished ? 0.5 : 1)


                .contentShape(Rectangle())
                // ⬇️ Dokununca odak aç; yüksek öncelikli olsun
                .highPriorityGesture(
                    TapGesture().onEnded { typing = true }
                )

                if state.isFinished {
                    VStack(spacing: 6) {
                        if state.isWin {
                            Text("Tebrikler 🎉")
                                .font(.title3).bold()
                            Text("Günün yanıtı: \(state.answer)")
                                .foregroundStyle(.secondary)
                        } else {
                            Text("Kaybettiniz 😔")
                                .font(.title3).bold()
                            Text("Günün yanıtı: \(state.answer)")
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.bottom, 16)
        }

        // Boş yere dokununca klavye kapansın
        .background(
            Color.clear
                .contentShape(Rectangle())
                .gesture(
                    TapGesture().onEnded {
                        typing = false
                        hideKeyboard()
                    }
                )
        )

        // GÖRÜNMEYEN TEXTFIELD – yalnızca oyun bitmediyse
        .overlay(alignment: .topLeading) {
            if !state.isFinished {
                InvisibleInputField(
                    text: $internalDraft,
                    isFocused: $typing,
                    submit: submit
                )
                .frame(width: 1, height: 1)   // 0x0 değil
                .opacity(0.01)
                .allowsHitTesting(false)
            }
        }

        .onAppear {
            internalDraft = state.currentInput
        }
        .onChange(of: internalDraft) { newValue in
            // Oyun bittiyse odak kapanık kalsın
            if state.isFinished {
                typing = false
                hideKeyboard()
                return
            }
            // Türkçe büyük harf + uzunluk sınırı
            let up = newValue.uppercased(with: Locale(identifier: "tr_TR"))
            let capped = String(up.prefix(mode.rawValue))
            if capped != state.currentInput {
                state.currentInput = capped
            }
            if capped != internalDraft {
                internalDraft = capped
            }
        }
        .onChange(of: state.currentInput) { newValue in
            if newValue.isEmpty { internalDraft = "" }
        }
    }

    private func submit() {
        state.submitGuess()
        // ✅ Doğru bildiyse sesi HEMEN çal
        if state.isWin {
            SoundPlayer.shared.playWin()
        }

        internalDraft = ""

        if state.isFinished {
            typing = false
            hideKeyboard()
        } else {
            typing = true
        }
    }
}

// Görünmez, odaklanınca yazı alanı olarak çalışan TextField
private struct InvisibleInputField: View {
    @Binding var text: String
    @FocusState.Binding var isFocused: Bool
    var submit: () -> Void

    var body: some View {
        TextField("", text: $text)
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled(true)
            .keyboardType(.default)
            .submitLabel(.go)
            .focused($isFocused)
            .onSubmit { submit() }
            .opacity(0.01)
            .disabled(false)
    }
}

// Klavyeyi kapatmak için yardımcı
extension View {
    func hideKeyboard() {
        #if canImport(UIKit)
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                        to: nil, from: nil, for: nil)
        #endif
    }
}

private struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [.purple, .pink, .orange],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
}
