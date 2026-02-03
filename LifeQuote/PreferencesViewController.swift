//
//  PreferencesViewController.swift
//  LifeQuote
//
//  Created by Blanca Barrufet on 15/12/25.
//

import UIKit

final class PreferencesViewController: UIViewController {

    private var preferences = QuotePreferencesModel()
    private let maxCharacters = 500

    private let primaryColor = UIColor(red: 0.36, green: 0.42, blue: 0.87, alpha: 1.0)
    private let purpleGradientStart = UIColor(red: 0.40, green: 0.35, blue: 0.96, alpha: 1.0)
    private let purpleGradientEnd = UIColor(red: 0.56, green: 0.35, blue: 0.96, alpha: 1.0)

    private var themesTableView: UITableView!
    private let themeTableViewHeight: CGFloat = 280 // enseñar unos 5 temas a la vez

    private var styleButtonsMap: [QuoteStyle: UIButton] = [:]

    private let saveButtonGradient = CAGradientLayer()

    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var describeTextView: UITextView!
    @IBOutlet weak var characterCountLabel: UILabel!
    @IBOutlet weak var inspirationalButton: UIButton!
    @IBOutlet weak var philosophicalButton: UIButton!
    @IBOutlet weak var humorousButton: UIButton!
    @IBOutlet weak var wisdomButton: UIButton!
    @IBOutlet weak var themesContainerView: UIView!
    @IBOutlet weak var quoteEnglishButton: UIButton!
    @IBOutlet weak var quoteSpanishButton: UIButton!
    @IBOutlet weak var saveButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadPreferences()
        setupKeyboardDismissal()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        saveButtonGradient.frame = saveButton.bounds

        for (_, button) in styleButtonsMap {
            if let gradientLayer = button.layer.sublayers?.first(where: { $0.name == "styleGradient" }) as? CAGradientLayer {
                gradientLayer.frame = button.bounds
            }
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func setupUI() {
        styleButtonsMap = [
            .inspirational: inspirationalButton,
            .philosophical: philosophicalButton,
            .humorous: humorousButton,
            .wisdom: wisdomButton
        ]

        describeTextView.delegate = self
        describeTextView.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)

        scrollView.keyboardDismissMode = .interactive

        setupSaveButtonGradient()
        setupThemeTableView()
        updateQuoteLanguageButtons()
    }

    private func setupSaveButtonGradient() {
        saveButtonGradient.colors = [purpleGradientStart.cgColor, purpleGradientEnd.cgColor]
        saveButtonGradient.startPoint = CGPoint(x: 0, y: 0.5)
        saveButtonGradient.endPoint = CGPoint(x: 1, y: 0.5)
        saveButtonGradient.cornerRadius = 28
        saveButton.layer.insertSublayer(saveButtonGradient, at: 0)
    }

    private func setupThemeTableView() {
        themesTableView = UITableView(frame: .zero, style: .plain)
        themesTableView.translatesAutoresizingMaskIntoConstraints = false
        themesTableView.delegate = self
        themesTableView.dataSource = self
        themesTableView.register(UITableViewCell.self, forCellReuseIdentifier: "ThemeCell")
        themesTableView.layer.cornerRadius = 12
        themesTableView.layer.borderWidth = 1
        themesTableView.layer.borderColor = UIColor.separator.withAlphaComponent(0.3).cgColor
        themesTableView.backgroundColor = .white
        themesTableView.rowHeight = 50
        themesTableView.isScrollEnabled = true
        themesTableView.allowsMultipleSelection = true
        themesTableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        
        themesContainerView.addSubview(themesTableView)
        
        NSLayoutConstraint.activate([
            themesTableView.topAnchor.constraint(equalTo: themesContainerView.topAnchor),
            themesTableView.leadingAnchor.constraint(equalTo: themesContainerView.leadingAnchor),
            themesTableView.trailingAnchor.constraint(equalTo: themesContainerView.trailingAnchor),
            themesTableView.bottomAnchor.constraint(equalTo: themesContainerView.bottomAnchor),
            themesTableView.heightAnchor.constraint(equalToConstant: themeTableViewHeight)
        ])
    }

    private func updateQuoteLanguageButtons() {
        let isEnglishSelected = preferences.selectedLanguage == .english
        updateLanguageButtonAppearance(quoteEnglishButton, isSelected: isEnglishSelected)
        updateLanguageButtonAppearance(quoteSpanishButton, isSelected: !isEnglishSelected)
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

    private func setupKeyboardDismissal() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    private func loadPreferences() {
        let userId = AuthService.shared.currentUserEmail
        preferences = PreferencesStore.shared.loadPreferences(userId: userId)
        updateUI()
    }

    private func updateUI() {
        if !preferences.idealQuoteDescription.isEmpty {
            describeTextView.text = preferences.idealQuoteDescription
            describeTextView.textColor = .label
            updateCharacterCount()
        } else {
            describeTextView.text = "E.g., I want motivational quotes about overcoming challenges"
            describeTextView.textColor = .placeholderText
        }

        for (style, button) in styleButtonsMap {
            let isSelected = preferences.selectedStyle == style
            updateStyleButtonAppearance(button, isSelected: isSelected)
        }

        themesTableView.reloadData()

        updateQuoteLanguageButtons()
    }

    private func updateCharacterCount() {
        let count: Int
        if describeTextView.textColor == .placeholderText {
            count = 0
        } else {
            count = describeTextView.text.count
        }
        characterCountLabel.text = "\(count) / \(maxCharacters) characters"
    }

    
    private func updateStyleButtonAppearance(_ button: UIButton, isSelected: Bool) {
        if isSelected {
            // Saco primero el gradient
            button.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })

            button.backgroundColor = purpleGradientStart
            button.setTitleColor(.white, for: .normal)

            let gradient = CAGradientLayer()
            gradient.colors = [purpleGradientStart.cgColor, purpleGradientEnd.cgColor]
            gradient.startPoint = CGPoint(x: 0, y: 0.5)
            gradient.endPoint = CGPoint(x: 1, y: 0.5)
            gradient.cornerRadius = 12
            gradient.frame = button.bounds
            gradient.name = "styleGradient"

            button.layer.insertSublayer(gradient, at: 0)
            button.layer.borderWidth = 0
        } else {
            button.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
            button.backgroundColor = .white
            button.setTitleColor(.label, for: .normal)
            button.layer.borderWidth = 1
            button.layer.borderColor = UIColor.separator.withAlphaComponent(0.3).cgColor
        }
    }


    @IBAction func backButtonTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }

    @IBAction func resetButtonTapped(_ sender: UIButton) {
        let alert = UIAlertController(
            title: "Reset Preferences",
            message: "Are you sure you want to reset all preferences to default?",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Reset", style: .destructive) { [weak self] _ in
            self?.resetToDefaults()
        })
        present(alert, animated: true)
    }

    @IBAction func styleButtonTapped(_ sender: UIButton) {
        var selectedStyle: QuoteStyle?

        // guardar estilos seleccionados
        for (style, button) in styleButtonsMap {
            if button == sender {
                selectedStyle = style
                break
            }
        }

        guard let style = selectedStyle else { return }
        preferences.selectedStyle = style


        for (buttonStyle, button) in styleButtonsMap {
            updateStyleButtonAppearance(button, isSelected: buttonStyle == style)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.updateStyleButtonFrames()
        }
    }

    @IBAction func quoteEnglishButtonTapped(_ sender: UIButton) {
        preferences.selectedLanguage = .english
        updateQuoteLanguageButtons()
    }

    @IBAction func quoteSpanishButtonTapped(_ sender: UIButton) {
        preferences.selectedLanguage = .spanish
        updateQuoteLanguageButtons()
    }

    @IBAction func saveButtonTapped(_ sender: UIButton) {
        if describeTextView.textColor != .placeholderText {
            preferences.idealQuoteDescription = describeTextView.text
        } else {
            preferences.idealQuoteDescription = ""
        }

        let userId = AuthService.shared.currentUserEmail
        PreferencesStore.shared.savePreferences(preferences, userId: userId)

        let alert = UIAlertController(title: "Saved", message: "Your preferences have been saved successfully.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }


    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    private func updateStyleButtonFrames() {
        for (style, button) in styleButtonsMap {
            let isSelected = preferences.selectedStyle == style
            updateStyleButtonAppearance(button, isSelected: isSelected)
        }
    }

    private func resetToDefaults() {
        preferences = QuotePreferencesModel()
        updateUI()

        describeTextView.text = "E.g., I want motivational quotes about overcoming challenges"
        describeTextView.textColor = .placeholderText
        updateCharacterCount()
    }
}

extension PreferencesViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return QuoteTheme.allCases.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ThemeCell", for: indexPath)
        let theme = QuoteTheme.allCases[indexPath.row]
        
        // configurar la cell
        var content = cell.defaultContentConfiguration()
        content.text = theme.rawValue
        content.textProperties.font = .systemFont(ofSize: 16, weight: .medium)
        content.textProperties.color = .label
        cell.contentConfiguration = content
        
        if preferences.selectedThemes.contains(theme) {
            cell.accessoryType = .checkmark
            cell.tintColor = primaryColor
        } else {
            cell.accessoryType = .none
        }
        
        cell.selectionStyle = .none
        cell.backgroundColor = .white
        
        return cell
    }
}

extension PreferencesViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let theme = QuoteTheme.allCases[indexPath.row]
        
        // effecto toggle
        if preferences.selectedThemes.contains(theme) {
            if preferences.selectedThemes.count > 1 {
                preferences.selectedThemes.remove(theme)
            }
        } else {
            preferences.selectedThemes.insert(theme)
        }
        
        tableView.reloadRows(at: [indexPath], with: .automatic)
    }
}

extension PreferencesViewController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == .placeholderText {
            textView.text = ""
            textView.textColor = .label
        }
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = "E.g., I want motivational quotes about overcoming challenges"
            textView.textColor = .placeholderText
        }
    }

    func textViewDidChange(_ textView: UITextView) {
        updateCharacterCount()
    }

    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: text)
        return updatedText.count <= maxCharacters
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
