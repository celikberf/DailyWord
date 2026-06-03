import SwiftUI

/// Dinamik grid (ekrana göre kutu boyutu ayarlayan)
struct ResponsiveGrid<Cell: View>: View {
    let rows: Int
    let columns: Int
    let hGap: CGFloat
    let vGap: CGFloat
    let outerPadding: CGFloat
    @ViewBuilder let cell: (_ r: Int, _ c: Int, _ size: CGFloat) -> Cell

    
    
    var body: some View {
        
        
        GeometryReader { geo in
            let W = geo.size.width - outerPadding * 2
            let H = geo.size.height - outerPadding * 2

            let tileW = (W - CGFloat(columns - 1) * hGap) / CGFloat(columns)
            let tileH = (H - CGFloat(rows - 1) * vGap) / CGFloat(rows)
            let tile = floor(min(tileW, tileH))

            let cols = Array(repeating: GridItem(.fixed(tile), spacing: hGap), count: columns)

            LazyVGrid(columns: cols, spacing: vGap) {
                ForEach(0..<rows, id: \.self) { r in
                    ForEach(0..<columns, id: \.self) { c in
                        cell(r, c, tile)
                            .frame(width: tile, height: tile)
                    }
                }
            }
            .padding(outerPadding)
        }
    }
}

struct GridView: View {
    let feedbacks: [GuessFeedback]
    let wordLength: Int
    let maxTries: Int
    var currentInput: String? = nil

    var body: some View {
        ResponsiveGrid(rows: maxTries,
                       columns: wordLength,
                       hGap: 6, vGap: 6,
                       outerPadding: 12) { row, col, size in
            
            if row < feedbacks.count {
                // Tamamlanmış tahmin
                let letter = feedbacks[row].letters[col]
                LetterBox(char: letter.char, mark: letter.mark)
                    .frame(width: size, height: size)
            } else if row == feedbacks.count {
                // Aktif satır
                let chars = Array((currentInput ?? ""))
                let ch: Character = col < chars.count ? chars[col] : " "
                LetterBox(char: ch, mark: .absent)
                    .frame(width: size, height: size)
            } else {
                // Boş satırlar
                LetterBox(char: " ", mark: .absent)
                    .opacity(0.35)
                    .frame(width: size, height: size)
            }
        }
    }
}

struct LetterBox: View {
    let char: Character
    let mark: LetterMark

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(fillColor(for: mark))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.white.opacity(0.8), lineWidth: 2) // 🔹 Kenarlık kalınlığı 2
                )

            Text(char == " " ? "" : String(char))
                .font(.system(size: 28, weight: .bold, design: .rounded)) // 🔹 Yazı da biraz büyüdü
                .foregroundColor(.white)
        }
        .animation(.easeInOut(duration: 0.2), value: mark)
    }

    private func fillColor(for mark: LetterMark) -> Color {
        switch mark {
        case .correct: return .green
        case .present: return .yellow
        case .absent:  return Color.white.opacity(0.15)
        }
    }
}

    private func fillColor(for mark: LetterMark) -> Color {
        switch mark {
        case .correct: return .green
        case .present: return .yellow
        case .absent:  return Color.white.opacity(0.10) // nötr
        }
        
        
    }



