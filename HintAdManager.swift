import Foundation
import GoogleMobileAds
import UIKit
import Combine

final class HintAdManager: NSObject, ObservableObject {
    @Published var availableHints: Int = 0      // Kullanıcının ipucu hakkı

    private var rewardedAd: RewardedAd?
    
    // Şimdilik TEST rewarded ID. Yayına çıkarken kendi ID’n ile değiştir.
    private let adUnitID = "ca-app-pub-3940256099942544/1712485313"

    override init() {
        super.init()
        loadAd()
    }

    /// Reklamı önceden yükle
    private func loadAd() {
        let request = GoogleMobileAds.Request()

        RewardedAd.load(
            with: adUnitID,          // DİKKAT: withAdUnitID değil, with
            request: request
        ) { [weak self] ad, error in
            guard let self = self else { return }

            if let error = error {
                print("❌ Rewarded ad yüklenemedi: \(error.localizedDescription)")
                self.rewardedAd = nil
                return
            }

            self.rewardedAd = ad
            self.rewardedAd?.fullScreenContentDelegate = self
            print("✅ Rewarded ad hazır.")
        }
    }

    /// Reklamı göster – başarılı izlenirse completion(true) döner
    func showAd(from root: UIViewController, completion: @escaping (Bool) -> Void) {
        guard let ad = rewardedAd else {
            print("⚠️ Gösterilecek hazır reklam yok, tekrar yükleniyor...")
            loadAd()
            completion(false)
            return
        }

        // Önce gösterilebilir mi diye kontrol et
        do {
            try ad.canPresent(from: root)   // DİKKAT: fromRootViewController değil, from
        } catch {
            print("❌ Ad sunulamadı: \(error.localizedDescription)")
            loadAd()
            completion(false)
            return
        }

        // Reklamı göster
        ad.present(from: root, userDidEarnRewardHandler: { [weak self] in
            guard let self = self else { return }

            let reward = ad.adReward
            print("🎁 Kullanıcı ödül kazandı: \(reward.amount) \(reward.type)")
            self.availableHints += 1        // 1 ipucu hakki ekle
            completion(true)
        })
    }
}

// MARK: - FullScreenContentDelegate
extension HintAdManager: FullScreenContentDelegate {
    func adWillPresentFullScreenContent(_ ad: any FullScreenPresentingAd) {
        print("📺 Reklam gösteriliyor.")
    }

    func ad(_ ad: any FullScreenPresentingAd,
            didFailToPresentFullScreenContentWithError error: any Error) {
        print("❌ Reklam gösterilemedi: \(error.localizedDescription)")
        rewardedAd = nil
        loadAd()
    }

    func adDidDismissFullScreenContent(_ ad: any FullScreenPresentingAd) {
        print("👋 Reklam kapandı, yenisini yüklüyorum.")
        rewardedAd = nil
        loadAd()
    }
}
