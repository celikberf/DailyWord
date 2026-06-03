import Foundation

enum GameMode: Int, CaseIterable, Identifiable {
    case four = 4, five = 5, six = 6, seven = 7
    
    var id: Int { rawValue }
    var title: String { "\(rawValue) Harf" }
    var maxTries: Int { 6 } // Wordle benzeri 6 tahmin hakkı
}
