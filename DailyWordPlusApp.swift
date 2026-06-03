import SwiftUI
import GoogleMobileAds

@main
struct DailyWordPlusApp: App {

    init() {
        // AdMob SDK başlat (SDK 12 için yeni API)
        MobileAds.shared.start(completionHandler: nil)
        // İstersen sadece: MobileAds.shared.start() da yazabilirsin
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
