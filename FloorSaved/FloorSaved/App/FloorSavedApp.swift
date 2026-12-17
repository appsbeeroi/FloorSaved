import SwiftUI
import UIKit
import AppsFlyerLib

enum BayPlate {
    static var number: String? {
        FloorLoom.read("rnwcyckbcwkhrvjsbjvc")
    }
}

final class BayWarden: NSObject, UIApplicationDelegate, AppsFlyerLibDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        BayBell.open(launchOptions)
        let flyer = AppsFlyerLib.shared()
        flyer.appsFlyerDevKey = BayTuning.mark ?? ""
        flyer.appleAppID = BayPlate.number ?? ""
        flyer.waitForATTUserAuthorization(timeoutInterval: 60)
        flyer.delegate = self
        flyer.isDebug = false
        if application.applicationState == .active {
            flyer.start()
        }
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        AppsFlyerLib.shared().start()
    }

    func onConversionDataSuccess(_ conversionInfo: [AnyHashable: Any]) {}

    func onConversionDataFail(_ error: any Error) {}
}

@main
struct FloorSavedApp: App {
    @UIApplicationDelegateAdaptor(BayWarden.self) private var warden

    init() {
        ReminderScheduler.shared.activate()
        SoundPlayer.shared.prepare()
    }

    var body: some Scene {
        WindowGroup {
            LaunchView()
                .modifier(BayMeasure())
                .preferredColorScheme(.dark)
                .tint(.berry)
        }
    }
}
