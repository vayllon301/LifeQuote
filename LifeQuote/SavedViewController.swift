//
//  SavedViewController.swift
//  LifeQuote
//
//  Created by Blanca Barrufet on 15/12/25.
//

import UIKit

final class SavedViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var emptyStateView: UIView!
    @IBOutlet weak var loadingIndicator: UIActivityIndicatorView!

    private let primaryColor = UIColor(red: 0.36, green: 0.42, blue: 0.87, alpha: 1.0)
    private var savedQuotes: [SavedQuote] = []
    private let refreshControl = UIRefreshControl()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        emptyStateView.isHidden = true
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchSavedQuotes()
    }

    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.showsVerticalScrollIndicator = false
        tableView.contentInset = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)
        tableView.register(SavedQuoteCell.self, forCellReuseIdentifier: SavedQuoteCell.identifier)

        refreshControl.tintColor = primaryColor
        refreshControl.addTarget(self, action: #selector(refreshQuotes), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    private func fetchSavedQuotes() {
        if savedQuotes.isEmpty {
            loadingIndicator.startAnimating()
        }

        SavedQuotesService.shared.fetchSavedQuotes { [weak self] result in
            guard let self = self else { return }

            self.loadingIndicator.stopAnimating()
            self.refreshControl.endRefreshing()

            switch result {
            case .success(let quotes):
                self.savedQuotes = quotes
                self.updateUI()
            case .failure(let error):
                print("SavedViewController - Error fetching quotes: \(error.localizedDescription)")
                self.showError(error.localizedDescription)
            }
        }
    }

    private func updateUI() {
        tableView.reloadData()

        let isEmpty = savedQuotes.isEmpty
        emptyStateView.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }

    private func deleteQuote(at indexPath: IndexPath) {
        let quote = savedQuotes[indexPath.row]

        SavedQuotesService.shared.deleteQuote(id: quote.id) { [weak self] result in
            guard let self = self else { return }

            switch result {
            case .success:
                self.savedQuotes.remove(at: indexPath.row)
                self.tableView.deleteRows(at: [indexPath], with: .automatic)
                self.updateUI()

                let feedbackGenerator = UINotificationFeedbackGenerator()
                feedbackGenerator.notificationOccurred(.success)
            case .failure(let error):
                self.showError("Failed to delete quote: \(error.localizedDescription)")
            }
        }
    }

    @objc private func refreshQuotes() {
        fetchSavedQuotes()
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

    private func navigateToQuoteDetails(_ savedQuote: SavedQuote) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let detailsVC = storyboard.instantiateViewController(withIdentifier: "QuoteDetailsViewController") as? QuoteDetailsViewController else {
            return
        }
        detailsVC.quote = savedQuote.toQuote()

        let userId = AuthService.shared.currentUserEmail
        let preferences = PreferencesStore.shared.loadPreferences(userId: userId)
        detailsVC.themes = preferences.selectedThemes.map { $0.rawValue }

        navigationController?.pushViewController(detailsVC, animated: true)
    }
}

extension SavedViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return savedQuotes.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: SavedQuoteCell.identifier, for: indexPath) as? SavedQuoteCell else {
            return UITableViewCell()
        }

        let quote = savedQuotes[indexPath.row]
        cell.configure(with: quote)
        return cell
    }
}

extension SavedViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let quote = savedQuotes[indexPath.row]
        navigateToQuoteDetails(quote)
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: NSLocalizedString("Delete", comment: "Delete action")) { [weak self] _, _, completionHandler in
            self?.deleteQuote(at: indexPath)
            completionHandler(true)
        }
        deleteAction.image = UIImage(systemName: "trash")

        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}

final class SavedQuoteCell: UITableViewCell {

    static let identifier = "SavedQuoteCell"

    private let primaryColor = UIColor(red: 0.36, green: 0.42, blue: 0.87, alpha: 1.0)

    private let cardView = UIView()
    private let quoteIconContainerView = UIView()
    private let quoteIconImageView = UIImageView()
    private let quoteLabel = UILabel()
    private let authorLabel = UILabel()
    private let chevronImageView = UIImageView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none

        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 16
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.05
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowRadius = 8
        cardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(cardView)

        quoteIconContainerView.backgroundColor = primaryColor
        quoteIconContainerView.layer.cornerRadius = 20
        quoteIconContainerView.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(quoteIconContainerView)

        let iconConfig = UIImage.SymbolConfiguration(pointSize: 14, weight: .bold)
        quoteIconImageView.image = UIImage(systemName: "quote.opening", withConfiguration: iconConfig)
        quoteIconImageView.tintColor = .white
        quoteIconImageView.contentMode = .scaleAspectFit
        quoteIconImageView.translatesAutoresizingMaskIntoConstraints = false
        quoteIconContainerView.addSubview(quoteIconImageView)

        quoteLabel.font = .systemFont(ofSize: 15, weight: .medium)
        quoteLabel.textColor = UIColor(red: 0.15, green: 0.15, blue: 0.2, alpha: 1.0)
        quoteLabel.numberOfLines = 2
        quoteLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(quoteLabel)

        authorLabel.font = .systemFont(ofSize: 13, weight: .regular)
        authorLabel.textColor = .secondaryLabel
        authorLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(authorLabel)

        let chevronConfig = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        chevronImageView.image = UIImage(systemName: "chevron.right", withConfiguration: chevronConfig)
        chevronImageView.tintColor = .tertiaryLabel
        chevronImageView.contentMode = .scaleAspectFit
        chevronImageView.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(chevronImageView)

        setupConstraints()
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            quoteIconContainerView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            quoteIconContainerView.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            quoteIconContainerView.widthAnchor.constraint(equalToConstant: 40),
            quoteIconContainerView.heightAnchor.constraint(equalToConstant: 40),

            quoteIconImageView.centerXAnchor.constraint(equalTo: quoteIconContainerView.centerXAnchor),
            quoteIconImageView.centerYAnchor.constraint(equalTo: quoteIconContainerView.centerYAnchor),

            quoteLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            quoteLabel.leadingAnchor.constraint(equalTo: quoteIconContainerView.trailingAnchor, constant: 12),
            quoteLabel.trailingAnchor.constraint(equalTo: chevronImageView.leadingAnchor, constant: -12),

            authorLabel.topAnchor.constraint(equalTo: quoteLabel.bottomAnchor, constant: 4),
            authorLabel.leadingAnchor.constraint(equalTo: quoteIconContainerView.trailingAnchor, constant: 12),
            authorLabel.trailingAnchor.constraint(equalTo: chevronImageView.leadingAnchor, constant: -12),
            authorLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16),

            chevronImageView.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            chevronImageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            chevronImageView.widthAnchor.constraint(equalToConstant: 12),
        ])
    }

    func configure(with quote: SavedQuote) {
        quoteLabel.text = "\"\(quote.quote)\""
        authorLabel.text = "— \(quote.author ?? "Unknown")"
    }
}
