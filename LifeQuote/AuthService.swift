import Foundation
import Supabase
import AuthenticationServices

final class AuthService {
    static let shared = AuthService()
    private init() {}

    private var client: SupabaseClient { SupabaseManager.shared.client }

    var currentUserEmail: String? {
        client.auth.currentUser?.email
    }

    var currentUserName: String? {
        // busco nombre de supabase
        if let metadata = client.auth.currentUser?.userMetadata {
            if let fullName = metadata["full_name"]?.stringValue {
                return fullName
            }
            if let name = metadata["name"]?.stringValue {
                return name
            }
        }
        return nil
    }

    var currentUserAvatarURL: URL? {
        // de google oauth tmb
        if let metadata = client.auth.currentUser?.userMetadata {
            if let avatarURLString = metadata["avatar_url"]?.stringValue,
               let url = URL(string: avatarURLString) {
                return url
            }
            if let pictureURLString = metadata["picture"]?.stringValue,
               let url = URL(string: pictureURLString) {
                return url
            }
        }
        return nil
    }

    var isSignedIn: Bool {
        client.auth.currentSession != nil
    }

    func signIn(email: String, password: String) async throws {
        _ = try await client.auth.signIn(email: email, password: password)
    }

    func signUp(email: String, password: String) async throws {
        _ = try await client.auth.signUp(email: email, password: password)
    }
    
    func signInWithGoogle(presentingViewController: UIViewController) async throws {
        // Suppabase
        let oauthURL = try client.auth.getOAuthSignInURL(
            provider: .google,
            redirectTo: URL(string: "lifequote://login-callback")
        )
        
        return try await withCheckedThrowingContinuation { continuation in
            Task { @MainActor in
                if #available(iOS 12.0, *) {
                    let session = ASWebAuthenticationSession(
                        url: oauthURL,
                        callbackURLScheme: "lifequote"
                    ) { callbackURL, error in
                        if let error = error {
                            print("OAuth error: \(error)")
                            continuation.resume(throwing: error)
                            return
                        }
                        
                        guard let callbackURL = callbackURL else {
                            let error = NSError(domain: "AuthService", code: -2, userInfo: [NSLocalizedDescriptionKey: "No callback URL received"])
                            continuation.resume(throwing: error)
                            return
                        }
                        
                        Task {
                            do {
                                try await self.handleOAuthCallback(url: callbackURL)
                                continuation.resume()
                            } catch {
                                continuation.resume(throwing: error)
                            }
                        }
                    }
                    session.presentationContextProvider = presentingViewController as? ASWebAuthenticationPresentationContextProviding
                    session.prefersEphemeralWebBrowserSession = false
                    session.start()
                } else {
                    UIApplication.shared.open(oauthURL)
                    continuation.resume()
                }
            }
        }
    }
    
    func handleOAuthCallback(url: URL) async throws {
        // maneja la url de oauth
        try await client.auth.session(from: url)
    }

    func signOut() async throws {
        try await client.auth.signOut()
    }
}

