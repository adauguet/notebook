//
//  NotebookApp.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

//import SwiftUI
//
//@main
//struct NotebookApp: App {
//    var body: some Scene {
//        WindowGroup {
//            ContentView().environmentObject(Model())
//        }
//    }
//}

// The following is intented to support iOS 13.
// If iOS 13 support is dropped, do not forget to remove Application Scene Manifest > Scene Configuration in Info.plist.
import SwiftUI
import Logging

@main
struct MainApp {
    static func main() {
        if #available(iOS 14.0, *) {
            MyNewUI.main()
        } else {
            UIApplicationMain(
                CommandLine.argc,
                CommandLine.unsafeArgv,
                nil,
                NSStringFromClass(AppDelegate.self))
        }
    }
}

@available(iOS 14.0, *)
struct MyNewUI: App {
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(Model())
        }
    }
}

//@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        return true
    }

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
}

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        if let windowScene = scene as? UIWindowScene {
            let window = UIWindow(windowScene: windowScene)
            window.rootViewController = UIHostingController(rootView: ContentView().environmentObject(Model()))
            self.window = window
            window.tintColor = UIColor(named: "AccentColor")
            window.makeKeyAndVisible()
        }
    }
}
