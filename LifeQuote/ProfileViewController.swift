//
//  ProfileViewController.swift
//  LifeQuote
//
//  Created by Blanca Barrufet on 15/12/25.
//

import UIKit

final class ProfileViewController: UIViewController {

    @IBOutlet weak var avatarImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var englishButton: UIButton!
    @IBOutlet weak var spanishButton: UIButton!
    @IBOutlet weak var signOutButton: UIButton!
    @IBOutlet weak var loadingIndicator: UIActivityIndicatorView!

    private let primaryColor = UIColor(red: 0.36, green: 0.42, blue: 0.87, alpha: 1.0)

    override func viewDidLoad() {
        super.viewDidLoad()
        configureAvatarImageView()
        loadUserData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateLanguageButtons()
    }

    private func configureAvatarImageView() {
        avatarImageView.layer.cornerRadius = 50
        avatarImageView.clipsToBounds = true
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.backgroundColor = primaryColor.withAlphaComponent(0.1)

        let config = UIImage.SymbolConfiguration(pointSize: 40, weight: .medium)
        avatarImageView.image = UIImage(systemName: "person.fill", withConfiguration: config)
        avatarImageView.tintColor = primaryColor
    }

    private func loadUserData() {
        emailLabel.text = AuthService.shared.currentUserEmail ?? "user@example.com"

        if let fullName = AuthService.shared.currentUserName {
            nameLabel.text = fullName
        } else if let email = AuthService.shared.currentUserEmail {
            let name = email.components(separatedBy: "@").first ?? "User"
            nameLabel.text = name.capitalized
        } else {
            nameLabel.text = NSLocalizedString("guest", comment: "Guest user name")
        }

        loadProfileImage()
    }

    private func loadProfileImage() {
        guard let avatarURL = AuthService.shared.currentUserAvatarURL else {
            return
        }
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: avatarURL)
                if let image = UIImage(data: data) {
                    await MainActor.run {
                        UIView.transition(with: avatarImageView, duration: 0.3, options: .transitionCrossDissolve) {
                            self.avatarImageView.image = image
                        }
                    }
                }
            } catch {
                print("ProfileViewController - Error loading avatar: \(error.localizedDescription)")
            }
        }
    }

    private func updateLanguageButtons() {
        let preferredLanguage = Locale.preferredLanguages.first ?? "en"
        let isEnglishSelected = !preferredLanguage.starts(with: "es")
        updateLanguageButtonAppearance(englishButton, isSelected: isEnglishSelected)
        updateLanguageButtonAppearance(spanishButton, isSelected: !isEnglishSelected)
    }

    private func updateLanguageButtonAppearance(_ button: UIButton, isSelected: Bool) {
        if isSelected {
            button.backgroundColor = primaryColor
            button.setTitleColor(.white, for: .normal)
            button.layer.borderWidth = 0
        } else {
            button.backgroundColor = .white
            button.setTitleColor(.label, for: .normal)
            button.layer.borderWidth = 1
            button.layer.borderColor = UIColor.separator.withAlphaComponent(0.3).cgColor
        }
    }

    private func setLoading(_ isLoading: Bool) {
        signOutButton.isEnabled = !isLoading

        if isLoading {
            signOutButton.setTitle("", for: .normal)
            loadingIndicator.startAnimating()
        } else {
            signOutButton.setTitle(NSLocalizedString("sign_out", comment: "Sign out button"), for: .normal)
            loadingIndicator.stopAnimating()
        }

        UIView.animate(withDuration: 0.2) {
            self.signOutButton.alpha = isLoading ? 0.7 : 1.0
        }
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(
            title: NSLocalizedString("error", comment: "Error alert title"),
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: NSLocalizedString("ok", comment: "OK button"), style: .default))
        present(alert, animated: true)
    }

    @IBAction func englishButtonTapped(_ sender: UIButton) {
        openLanguageSettings()
    }

    @IBAction func spanishButtonTapped(_ sender: UIButton) {
        openLanguageSettings()
    }

    private func openLanguageSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    @IBAction func signOutButtonTapped(_ sender: UIButton) {
        setLoading(true)
        Task { @MainActor in
            do {
                try await AuthService.shared.signOut()
                navigateToLogin()
            } catch {
                showError(error.localizedDescription)
                setLoading(false)
            }
        }
    }

    private func navigateToLogin() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let loginVC = storyboard.instantiateInitialViewController() {
            loginVC.modalPresentationStyle = .fullScreen

            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                window.rootViewController = loginVC
                window.makeKeyAndVisible()

                UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: nil)
            }
        }
    }
}
