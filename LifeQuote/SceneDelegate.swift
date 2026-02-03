//
//  SceneDelegate.swift
//  LifeQuote
//
//  Created by Blanca Barrufet on 15/12/25.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        if AuthService.shared.isSignedIn {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let tabBarController = storyboard.instantiateViewController(withIdentifier: "MainTabBarController") as? UITabBarController {
                window = UIWindow(windowScene: windowScene)
                window?.rootViewController = tabBarController
                window?.makeKeyAndVisible()
                return
            }
        }
        
        if let urlContext = connectionOptions.urlContexts.first {
            handleIncomingURL(urlContext.url)
        }
    }
    
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        
        guard let url = URLContexts.first?.url else { return }
        handleIncomingURL(url)
    }
    
    private func handleIncomingURL(_ url: URL) {
        
        guard url.scheme == "lifequote",
              url.host == "login-callback" else {
            return
        }
        
        Task {
            do {
                try await AuthService.shared.handleOAuthCallback(url: url)
                
                await MainActor.run {
                    navigateToMainTabBar()
                }
            } catch {
                print("OAuth callback error: \(error.localizedDescription)")
                
                await MainActor.run {
                    if let viewController = window?.rootViewController as? ViewController {
                        viewController.handleOAuthError(error)
                    }
                }
            }
        }
    }
    
    private func navigateToMainTabBar() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let tabBarController = storyboard.instantiateViewController(withIdentifier: "MainTabBarController") as? UITabBarController {
            tabBarController.modalPresentationStyle = .fullScreen

            if let rootVC = window?.rootViewController {
                if rootVC.presentedViewController != nil {
                    rootVC.dismiss(animated: false) {
                        self.window?.rootViewController = tabBarController
                    }
                } else {
                    window?.rootViewController = tabBarController
                }
            }
        }
    }

    func checkAuthState() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)

        if AuthService.shared.isSignedIn {
            if let tabBarController = storyboard.instantiateViewController(withIdentifier: "MainTabBarController") as? UITabBarController {
                window?.rootViewController = tabBarController
            }
        } else {
            if let loginVC = storyboard.instantiateInitialViewController() {
                window?.rootViewController = loginVC
            }
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }
}

