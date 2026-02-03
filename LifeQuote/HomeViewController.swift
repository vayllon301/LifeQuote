//
//  HomeViewController.swift
//  LifeQuote
//
//  Created by Blanca Barrufet on 15/12/25.
//

import UIKit

final class HomeViewController: UIViewController {

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var generateButton: UIButton!
    @IBOutlet weak var quoteCardView: UIView!
    @IBOutlet weak var quoteIconContainerView: UIView!
    @IBOutlet weak var quoteIconImageView: UIImageView!
    @IBOutlet weak var quoteTextLabel: UILabel!
    @IBOutlet weak var authorBarView: UIView!
    @IBOutlet weak var authorLabel: UILabel!
    @IBOutlet weak var tagsStackView: UIStackView!
    @IBOutlet weak var dislikeButton: UIButton!
    @IBOutlet weak var likeButton: UIButton!
    @IBOutlet weak var loadingIndicator: UIActivityIndicatorView!

    private let primaryColor = UIColor(red: 0.36, green: 0.42, blue: 0.87, alpha: 1.0)
    private let purpleGradientStart = UIColor(red: 0.40, green: 0.35, blue: 0.96, alpha: 1.0)
    private let purpleGradientEnd = UIColor(red: 0.56, green: 0.35, blue: 0.96, alpha: 1.0)

    private var currentQuotes: [Quote] = []
    private var currentQuoteIndex = 0
    private var generateButtonGradient: CAGradientLayer?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupGenerateButtonGradient()
        setupCardTapGesture()
        loadInitialQuote()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        generateButtonGradient?.frame = generateButton.bounds
    }

    private func setupGenerateButtonGradient() {
        let gradient = CAGradientLayer()
        gradient.colors = [purpleGradientStart.cgColor, purpleGradientEnd.cgColor]
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 0.5)
        gradient.cornerRadius = 25
        generateButton.layer.insertSublayer(gradient, at: 0)
        generateButtonGradient = gradient
    }

    private func setupCardTapGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(quoteCardTapped))
        quoteCardView.addGestureRecognizer(tapGesture)
        quoteCardView.isUserInteractionEnabled = true
    }

    private func loadInitialQuote() {
        displaySampleQuote()
    }

    private func displaySampleQuote() {
        let sampleQuote = Quote(
            quote: "The only way to do great work is to love what you do.",
            author: "Steve Jobs",
            location: "",
            interpretation: "Passion is the key to excellence and fulfillment in your work."
        )
        displayQuote(sampleQuote, themes: ["Motivation", "Inspiration"])
    }

    private func fetchQuotesFromAPI() {
        showLoading(true)

        let userId = AuthService.shared.currentUserEmail
        var preferences = PreferencesStore.shared.loadPreferences(userId: userId)

        if preferences.idealQuoteDescription.isEmpty {
            preferences.idealQuoteDescription = "Inspirational quotes about life and success"
        }
        if preferences.selectedThemes.isEmpty {
            preferences.selectedThemes = [.motivation]
        }

        print("HomeViewController - Fetching quotes with preferences:")
        print("  Description: \(preferences.idealQuoteDescription)")
        print("  Themes: \(preferences.selectedThemes.map { $0.rawValue })")
        print("  Style: \(preferences.selectedStyle.rawValue)")
        print("  Language: \(preferences.selectedLanguage.rawValue)")

        QuoteService.shared.fetchQuotes(preferences: preferences) { [weak self] result in
            guard let self = self else { return }
            self.showLoading(false)

            switch result {
            case .success(let quotes):
                print("HomeViewController - Received \(quotes.count) quotes")
                if quotes.isEmpty {
                    self.showError("No quotes found. Try adjusting your preferences.")
                } else {
                    self.currentQuotes = quotes
                    self.currentQuoteIndex = 0
                    self.displayCurrentQuote()
                }
            case .failure(let error):
                print("HomeViewController - Error: \(error.localizedDescription)")
                self.showError(error.localizedDescription)
            }
        }
    }

    private func displayCurrentQuote() {
        guard currentQuoteIndex < currentQuotes.count else {
            fetchQuotesFromAPI()
            return
        }

        let quote = currentQuotes[currentQuoteIndex]
        let userId = AuthService.shared.currentUserEmail
        let preferences = PreferencesStore.shared.loadPreferences(userId: userId)
        let themes = preferences.selectedThemes.map { $0.rawValue }

        displayQuote(quote, themes: themes)
    }

    private func displayQuote(_ quote: Quote, themes: [String]) {
        UIView.transition(with: quoteCardView, duration: 0.3, options: .transitionCrossDissolve) {
            let quoteText = quote.quote
            if quoteText.hasPrefix("\"") && quoteText.hasSuffix("\"") {
                self.quoteTextLabel.text = quoteText
            } else {
                self.quoteTextLabel.text = "\"\(quoteText)\""
            }
            self.authorLabel.text = "— \(quote.author)"
        }

        updateTags(themes)
    }

    private func updateTags(_ themes: [String]) {
        tagsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let displayThemes = Array(themes.prefix(2))
        for theme in displayThemes {
            let tagView = createTagView(title: theme)
            tagsStackView.addArrangedSubview(tagView)
        }
    }

    private func createTagView(title: String) -> UIView {
        let container = UIView()
        container.backgroundColor = primaryColor.withAlphaComponent(0.1)
        container.layer.cornerRadius = 14
        container.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = primaryColor
        label.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(label)

        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 6),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -6),
            container.heightAnchor.constraint(equalToConstant: 28)
        ])

        return container
    }

    private func showLoading(_ show: Bool) {
        if show {
            loadingIndicator.startAnimating()
            generateButton.isEnabled = false
            generateButton.alpha = 0.6
        } else {
            loadingIndicator.stopAnimating()
            generateButton.isEnabled = true
            generateButton.alpha = 1.0
        }
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(
            title: NSLocalizedString("Error", comment: "Error alert title"),
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK button"), style: .default))
        present(alert, animated: true)
    }

    @IBAction func generateButtonTapped(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1, animations: {
            sender.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                sender.transform = .identity
            }
        }

        fetchQuotesFromAPI()
    }

    @IBAction func dislikeButtonTapped(_ sender: UIButton) {
        animateButtonTap(sender)

        UIView.animate(withDuration: 0.3, animations: {
            self.quoteCardView.transform = CGAffineTransform(translationX: -self.view.bounds.width, y: 0)
            self.quoteCardView.alpha = 0
        }) { _ in
            self.quoteCardView.transform = .identity
            self.quoteCardView.alpha = 1
            self.showNextQuote()
        }
    }

    @IBAction func likeButtonTapped(_ sender: UIButton) {
        animateButtonTap(sender)

        let heartConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        sender.setImage(UIImage(systemName: "heart.fill", withConfiguration: heartConfig), for: .normal)

        saveCurrentQuote()

        UIView.animate(withDuration: 0.3, animations: {
            self.quoteCardView.transform = CGAffineTransform(translationX: self.view.bounds.width, y: 0)
            self.quoteCardView.alpha = 0
        }) { _ in
            self.quoteCardView.transform = .identity
            self.quoteCardView.alpha = 1

            sender.setImage(UIImage(systemName: "heart", withConfiguration: heartConfig), for: .normal)

            self.showNextQuote()
        }
    }

    private func animateButtonTap(_ button: UIButton) {
        UIView.animate(withDuration: 0.1, animations: {
            button.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                button.transform = .identity
            }
        }
    }

    private func showNextQuote() {
        currentQuoteIndex += 1
        displayCurrentQuote()
    }

    private func saveCurrentQuote() {
        guard currentQuoteIndex < currentQuotes.count else { return }
        let quote = currentQuotes[currentQuoteIndex]

        SavedQuotesService.shared.saveQuote(quote) { [weak self] result in
            switch result {
            case .success:
                print("HomeViewController - Quote saved to Supabase")
                let feedbackGenerator = UINotificationFeedbackGenerator()
                feedbackGenerator.notificationOccurred(.success)
            case .failure(let error):
                print("HomeViewController - Error saving quote: \(error.localizedDescription)")
                self?.showError("Failed to save quote: \(error.localizedDescription)")
            }
        }
    }

    @objc private func quoteCardTapped() {
        let quote: Quote
        if currentQuoteIndex < currentQuotes.count {
            quote = currentQuotes[currentQuoteIndex]
        } else {
            quote = Quote(
                quote: "The only way to do great work is to love what you do.",
                author: "Steve Jobs",
                location: "Stanford University, Palo Alto, California",
                interpretation: "This quote emphasizes the importance of passion in achieving excellence. When you genuinely love what you do, work transforms from obligation into inspiration. Steve Jobs believed that intrinsic motivation—the joy derived from the work itself—is the key differentiator between good and great accomplishments."
            )
        }

        navigateToQuoteDetails(quote: quote)
    }

    private func navigateToQuoteDetails(quote: Quote) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let detailsVC = storyboard.instantiateViewController(withIdentifier: "QuoteDetailsViewController") as? QuoteDetailsViewController else {
            return
        }

        detailsVC.quote = quote

        let userId = AuthService.shared.currentUserEmail
        let preferences = PreferencesStore.shared.loadPreferences(userId: userId)
        detailsVC.themes = preferences.selectedThemes.map { $0.rawValue }

        navigationController?.pushViewController(detailsVC, animated: true)
    }
}
