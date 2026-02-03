//
//  ViewController.swift
//  LifeQuote
//
//  Created by Blanca Barrufet on 20/1/26.
//

import UIKit
import AuthenticationServices

final class ViewController: UIViewController {
    
    // MARK: - Types
    
    private enum Mode {
        case login
        case register
        
        var title: String {
            switch self {
            case .login: return "Welcome Back"
            case .register: return "Create Account"
            }
        }
        
        var subtitle: String {
            switch self {
            case .login: return "Sign in to continue your journey"
            case .register: return "Start your inspirational journey"
            }
        }
        
        var actionTitle: String {
            switch self {
            case .login: return "Sign In"
            case .register: return "Create Account"
            }
        }
        
        var switchPrompt: String {
            switch self {
            case .login: return "Don't have an account?"
            case .register: return "Already have an account?"
            }
        }
        
        var switchAction: String {
            switch self {
            case .login: return "Sign Up"
            case .register: return "Sign In"
            }
        }
    }
    
    // MARK: - IBOutlets
    
    @IBOutlet weak var logoContainerView: UIView!
    @IBOutlet weak var appNameLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    
    @IBOutlet weak var emailContainer: UIView!
    @IBOutlet weak var emailField: UITextField!
    
    @IBOutlet weak var passwordContainer: UIView!
    @IBOutlet weak var passwordField: UITextField!
    @IBOutlet weak var passwordToggle: UIButton!
    
    @IBOutlet weak var confirmPasswordContainer: UIView!
    @IBOutlet weak var confirmPasswordField: UITextField!
    @IBOutlet weak var confirmPasswordToggle: UIButton!
    @IBOutlet weak var confirmPasswordHeightConstraint: NSLayoutConstraint!
    
    @IBOutlet weak var actionButton: UIButton!
    @IBOutlet weak var spinner: UIActivityIndicatorView!
    @IBOutlet weak var statusLabel: UILabel!
    
    @IBOutlet weak var googleButton: UIButton!
    
    @IBOutlet weak var switchPromptLabel: UILabel!
    @IBOutlet weak var switchActionButton: UIButton!
    
    // MARK: - Properties
    
    private var mode: Mode = .login {
        didSet {
            updateUIForMode(animated: true)
        }
    }
    
    private var confirmPasswordVisibleHeightConstraint: NSLayoutConstraint?
    
    // MARK: - Colors
    
    private let primaryColor = UIColor(red: 0.36, green: 0.42, blue: 0.87, alpha: 1.0)
    private let secondaryColor = UIColor(red: 0.56, green: 0.35, blue: 0.85, alpha: 1.0)
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupKeyboardHandling()
        updateUIForMode(animated: false)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        // If Supabase has a persisted session, skip auth.
        if AuthService.shared.isSignedIn, presentedViewController == nil {
            presentHome()
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateGradients()
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        // Configure text field delegates
        emailField.delegate = self
        passwordField.delegate = self
        confirmPasswordField.delegate = self
        
        // Store the visible height constraint
        confirmPasswordVisibleHeightConstraint = confirmPasswordContainer.heightAnchor.constraint(equalToConstant: 56)
        
        // Configure action button gradient
        actionButton.backgroundColor = .clear
        
        // Configure Google button with icon
        setupGoogleButton()
    }
    
    private func setupGoogleButton() {
        // Configure Google button with icon
        // For now, using a placeholder icon. You should add a Google logo asset to your project
        // and replace this with: UIImage(named: "google-logo")
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
        let icon = UIImage(systemName: "g.circle.fill", withConfiguration: config)
        
        googleButton.setImage(icon, for: .normal)
        googleButton.tintColor = .label
        googleButton.semanticContentAttribute = .forceLeftToRight
        googleButton.imageView?.contentMode = .scaleAspectFit
        
        // Adjust spacing between icon and text
        googleButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -8, bottom: 0, right: 8)
        googleButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: -8)
    }
    
    private func updateGradients() {
        // Add gradient to action button
        actionButton.layer.sublayers?.filter { $0 is CAGradientLayer }.forEach { $0.removeFromSuperlayer() }
        
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [primaryColor.cgColor, secondaryColor.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        gradientLayer.frame = actionButton.bounds
        gradientLayer.cornerRadius = 16
        actionButton.layer.insertSublayer(gradientLayer, at: 0)
        
        // Add shadow
        actionButton.layer.shadowColor = primaryColor.cgColor
        actionButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        actionButton.layer.shadowRadius = 12
        actionButton.layer.shadowOpacity = 0.3
    }
    
    // MARK: - Keyboard Handling
    
    private func setupKeyboardHandling() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let scrollView = view.subviews.first as? UIScrollView,
              let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let bottom = keyboardFrame.height - view.safeAreaInsets.bottom
        scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: max(0, bottom), right: 0)
        scrollView.verticalScrollIndicatorInsets = UIEdgeInsets(top: 0, left: 0, bottom: max(0, bottom), right: 0)
    }
    
    @objc private func keyboardWillHide(_ notification: Notification) {
        guard let scrollView = view.subviews.first as? UIScrollView else { return }
        scrollView.contentInset = .zero
        scrollView.verticalScrollIndicatorInsets = .zero
    }
    
    // MARK: - UI Updates
    
    private func updateUIForMode(animated: Bool) {
        titleLabel.text = mode.title
        subtitleLabel.text = mode.subtitle
        actionButton.setTitle(mode.actionTitle, for: .normal)
        switchPromptLabel.text = mode.switchPrompt
        switchActionButton.setTitle(mode.switchAction, for: .normal)
        statusLabel.text = nil
        
        let showConfirmPassword = mode == .register
        confirmPasswordField.isEnabled = showConfirmPassword
        confirmPasswordField.text = ""
        
        confirmPasswordHeightConstraint.isActive = !showConfirmPassword
        confirmPasswordVisibleHeightConstraint?.isActive = showConfirmPassword
        
        if animated {
            UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut) {
                self.confirmPasswordContainer.alpha = showConfirmPassword ? 1 : 0
                self.view.layoutIfNeeded()
            }
        } else {
            confirmPasswordContainer.alpha = showConfirmPassword ? 1 : 0
        }
    }
    
    private func highlightField(_ container: UIView, hasError: Bool) {
        UIView.animate(withDuration: 0.2) {
            container.layer.borderColor = hasError ? UIColor.systemRed.cgColor : UIColor.separator.cgColor
            container.layer.borderWidth = hasError ? 2 : 1
        }
    }
    
    // MARK: - IBActions
    
    @IBAction func togglePasswordVisibility(_ sender: UIButton) {
        let isPasswordField = sender == passwordToggle
        let textField = isPasswordField ? passwordField : confirmPasswordField
        textField?.isSecureTextEntry.toggle()
        
        let eyeConfig = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)
        let imageName = textField?.isSecureTextEntry == true ? "eye.slash.fill" : "eye.fill"
        sender.setImage(UIImage(systemName: imageName, withConfiguration: eyeConfig), for: .normal)
    }
    
    @IBAction func toggleConfirmPasswordVisibility(_ sender: UIButton) {
        togglePasswordVisibility(sender)
    }
    
    @IBAction func didTapSwitchMode(_ sender: Any) {
        mode = mode == .login ? .register : .login
    }
    
    @IBAction func didTapAction(_ sender: Any) {
        statusLabel.text = nil
        dismissKeyboard()
        
        // Reset field highlights
        highlightField(emailContainer, hasError: false)
        highlightField(passwordContainer, hasError: false)
        highlightField(confirmPasswordContainer, hasError: false)
        
        let email = (emailField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordField.text ?? ""
        let confirmPassword = confirmPasswordField.text ?? ""
        
        // Validation
        guard !email.isEmpty else {
            highlightField(emailContainer, hasError: true)
            statusLabel.text = "Please enter your email address."
            return
        }
        
        guard isValidEmail(email) else {
            highlightField(emailContainer, hasError: true)
            statusLabel.text = "Please enter a valid email address."
            return
        }
        
        guard !password.isEmpty else {
            highlightField(passwordContainer, hasError: true)
            statusLabel.text = "Please enter your password."
            return
        }
        
        guard password.count >= 6 else {
            highlightField(passwordContainer, hasError: true)
            statusLabel.text = "Password must be at least 6 characters."
            return
        }
        
        if mode == .register {
            guard !confirmPassword.isEmpty else {
                highlightField(confirmPasswordContainer, hasError: true)
                statusLabel.text = "Please confirm your password."
                return
            }
            
            guard password == confirmPassword else {
                highlightField(passwordContainer, hasError: true)
                highlightField(confirmPasswordContainer, hasError: true)
                statusLabel.text = "Passwords do not match."
                return
            }
        }
        
        setLoading(true)
        
        Task { @MainActor in
            do {
                switch mode {
                case .login:
                    try await AuthService.shared.signIn(email: email, password: password)
                case .register:
                    try await AuthService.shared.signUp(email: email, password: password)
                }
                setLoading(false)
                presentHome()
            } catch {
                statusLabel.text = error.localizedDescription
                setLoading(false)
            }
        }
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func setLoading(_ isLoading: Bool) {
        actionButton.isEnabled = !isLoading
        emailField.isEnabled = !isLoading
        passwordField.isEnabled = !isLoading
        confirmPasswordField.isEnabled = !isLoading && mode == .register
        switchActionButton.isEnabled = !isLoading
        
        if isLoading {
            actionButton.setTitle("", for: .normal)
            spinner.startAnimating()
        } else {
            actionButton.setTitle(mode.actionTitle, for: .normal)
            spinner.stopAnimating()
        }
        
        UIView.animate(withDuration: 0.2) {
            self.actionButton.alpha = isLoading ? 0.7 : 1.0
        }
    }
    
    private func presentHome() {
        let tabBarController = UITabBarController()
        tabBarController.modalPresentationStyle = .fullScreen

        // Create view controllers for each tab
        let homeVC = HomeViewController()
        homeVC.title = "Home"
        let homeNav = UINavigationController(rootViewController: homeVC)
        homeNav.tabBarItem = UITabBarItem(title: "Home", image: UIImage(systemName: "house.fill"), tag: 0)

        let savedVC = SavedViewController()
        savedVC.title = "Saved"
        savedVC.tabBarItem = UITabBarItem(title: "Saved", image: UIImage(systemName: "bookmark.fill"), tag: 1)

        let preferencesVC = PreferencesViewController()
        preferencesVC.title = "Preferences"
        preferencesVC.tabBarItem = UITabBarItem(title: "Preferences", image: UIImage(systemName: "gearshape.fill"), tag: 2)

        let profileVC = ProfileViewController()
        profileVC.title = "Profile"
        profileVC.tabBarItem = UITabBarItem(title: "Profile", image: UIImage(systemName: "person.fill"), tag: 3)

        // Set the view controllers
        tabBarController.viewControllers = [homeNav, savedVC, preferencesVC, profileVC]

        // Configure tab bar appearance
        tabBarController.tabBar.tintColor = UIColor(red: 0.36, green: 0.42, blue: 0.87, alpha: 1.0)

        present(tabBarController, animated: true)
    }
    
    // MARK: - Google Sign In
    
    @IBAction func didTapGoogleSignIn(_ sender: Any) {
        statusLabel.text = nil
        dismissKeyboard()
        
        Task { @MainActor in
            do {
                setLoading(true)
                try await AuthService.shared.signInWithGoogle(presentingViewController: self)
                // OAuth succeeded, navigate to home
                setLoading(false)
                presentHome()
            } catch {
                // Handle user cancellation gracefully
                let nsError = error as NSError
                if nsError.domain == "com.apple.AuthenticationServices.WebAuthenticationSession" && nsError.code == 1 {
                    // User cancelled - just stop loading, don't show error
                    statusLabel.text = nil
                } else {
                    statusLabel.text = "Google sign in failed: \(error.localizedDescription)"
                }
                setLoading(false)
            }
        }
    }
    
    // Called by SceneDelegate after successful OAuth callback
    func handleSuccessfulOAuth() {
        setLoading(false)
        presentHome()
    }
    
    // Called by SceneDelegate if OAuth callback fails
    func handleOAuthError(_ error: Error) {
        statusLabel.text = "Authentication failed: \(error.localizedDescription)"
        setLoading(false)
    }
}

// MARK: - ASWebAuthenticationPresentationContextProviding

@available(iOS 12.0, *)
extension ViewController: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        return view.window ?? ASPresentationAnchor()
    }
}

// MARK: - UITextFieldDelegate

extension ViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == emailField {
            passwordField.becomeFirstResponder()
        } else if textField == passwordField {
            if mode == .register {
                confirmPasswordField.becomeFirstResponder()
            } else {
                didTapAction(textField)
            }
        } else if textField == confirmPasswordField {
            didTapAction(textField)
        }
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        let container: UIView
        if textField == emailField {
            container = emailContainer
        } else if textField == passwordField {
            container = passwordContainer
        } else {
            container = confirmPasswordContainer
        }
        
        UIView.animate(withDuration: 0.2) {
            container.layer.borderColor = self.primaryColor.cgColor
            container.layer.borderWidth = 2
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        let container: UIView
        if textField == emailField {
            container = emailContainer
        } else if textField == passwordField {
            container = passwordContainer
        } else {
            container = confirmPasswordContainer
        }
        
        UIView.animate(withDuration: 0.2) {
            container.layer.borderColor = UIColor.separator.cgColor
            container.layer.borderWidth = 1
        }
    }
}
