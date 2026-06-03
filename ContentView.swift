import SwiftUI

struct ContentView: View {
    @State private var showIntro = true        // Splash görünür mü?
    @State private var introVisible = false    // Splash iç animasyon (opacity/scale)

    var body: some View {
        NavigationStack {
            ZStack {
                // Arka plan
                LinearGradient(
                    colors: [.purple, .pink, .orange],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                // Ana menü (butonlar)
                MenuView()
                    .opacity(showIntro ? 0 : 1) // intro biter bitmez görünür olsun
            }
            .overlay {
                if showIntro {
                    IntroOverlay(introVisible: $introVisible)
                        .transition(.opacity)
                        .ignoresSafeArea()
                }
            }
            .onAppear {
                // Animasyon sırası: 0.8sn fade-in → 0.4sn bekle → 0.8sn fade-out
                introVisible = false
                withAnimation(.easeInOut(duration: 0.8)) {
                    introVisible = true
                }
                Task {
                    try? await Task.sleep(nanoseconds: 2_200_000_000) // 3 saniye bekleme süresi
                    withAnimation(.easeInOut(duration: 0.8)) {
                        introVisible = false
                    }
                    try? await Task.sleep(nanoseconds: 800_000_000)
                    showIntro = false
                }

            }
        }
        
    }
}

// Splash katmanı: “Günlük Kelime”
private struct IntroOverlay: View {
    @Binding var introVisible: Bool

    var body: some View {
        ZStack {
            // hafif koyu perde
            Color.black.opacity(0.25)

            // yazı kartı
            Text("Günlük Kelime +")
                .font(.system(size: 44, weight: .heavy, design: .rounded))
                .padding(.horizontal, 24)
                .padding(.vertical, 18)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.3), lineWidth: 1)
                )
                .foregroundStyle(.white)
                .shadow(radius: 20, y: 10)
                .opacity(introVisible ? 1 : 0)
                .scaleEffect(introVisible ? 1.0 : 0.92)   // hafif zoom
                .blur(radius: introVisible ? 0 : 6)      // silinik giriş/çıkış
                .animation(.easeInOut(duration: 0.8), value: introVisible)
        }
    }
}

// Ana menü: 4 buton
private struct MenuView: View {
    var body: some View {
        VStack(spacing: 40) {
            VStack(spacing: 15) {
                Text("Günlük Kelime")
                    .font(.largeTitle).bold()
                    .foregroundColor(.white)
                    .italic()
                Text("Hangi uzunlukta kelime?")
                    .foregroundColor(.white.opacity(0.9))
                    .italic()
            }
            .padding(.top, 100)

            VStack(spacing: 33) {
                ModeLink(mode: .four,  label: "4 Harfli Kelime")
                    .italic()
                    
                ModeLink(mode: .five,  label: "5 Harfli Kelime")
                    .italic()
                ModeLink(mode: .six,   label: "6 Harfli Kelime")
                    .italic()
                ModeLink(mode: .seven, label: "7 Harfli Kelime")
                    .italic()
            }
            .padding(.horizontal, 24)

            Spacer()
        }
    }
}

// Mod’a götüren tekil buton
private struct ModeLink: View {
    let mode: GameMode
    let label: String

    var body: some View {
        NavigationLink {
            GameBoardView(mode: mode)
        } label: {
            HStack {
                Text(label)
                    .font(.title3).bold()
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.headline)
            }
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
            )
        }
        .tint(.white)
    }
    
}

