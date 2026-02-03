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
        // For web-based OAuth (Google configured as web app)
        // We'll use Supabase's built-in OAuth which handles PKCE automatically
        let oauthURL = try await client.auth.getOAuthSignInURL(
            provider: .google,
            redirectTo: URL(string: "lifequote://login-callback")
        )
        
        // Use a continuation to make the callback-based API work with async/await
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
                        
                        // Process the callback URL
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
                    // For iOS < 12, we'll rely on SceneDelegate to handle the callback
                    continuation.resume()
                }
            }
        }
    }
    
    func handleOAuthCallback(url: URL) async throws {
        // Handle the OAuth callback URL
        try await client.auth.session(from: url)
    }

    func signOut() async throws {
        try await client.auth.signOut()
    }
}

