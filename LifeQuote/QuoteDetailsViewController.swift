//
//  QuoteDetailsViewController.swift
//  LifeQuote
//
//  Created by Blanca Barrufet on 15/12/25.
//

import UIKit
import MapKit

final class QuoteDetailsViewController: UIViewController {

    var quote: Quote?
    var themes: [String] = []

    private let primaryColor = UIColor(red: 0.36, green: 0.42, blue: 0.87, alpha: 1.0)
    private var isSaved = false

    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var quoteIconContainerView: UIView!
    @IBOutlet weak var quoteIconImageView: UIImageView!
    @IBOutlet weak var quoteTextLabel: UILabel!
    @IBOutlet weak var authorBarView: UIView!
    @IBOutlet weak var authorLabel: UILabel!
    @IBOutlet weak var interpretationCardView: UIView!
    @IBOutlet weak var sparklesIconView: UIView!
    @IBOutlet weak var sparklesImageView: UIImageView!
    @IBOutlet weak var interpretationTitleLabel: UILabel!
    @IBOutlet weak var interpretationTextLabel: UILabel!
    @IBOutlet weak var keyThemesLabel: UILabel!
    @IBOutlet weak var themesStackView: UIStackView!
    @IBOutlet weak var originTitleLabel: UILabel!
    @IBOutlet weak var originCardView: UIView!
    @IBOutlet weak var locationIconView: UIView!
    @IBOutlet weak var locationIconImageView: UIImageView!
    @IBOutlet weak var locationNameLabel: UILabel!
    @IBOutlet weak var locationDetailsLabel: UILabel!
    @IBOutlet weak var mapView: MKMapView!

    override func viewDidLoad() {
        super.viewDidLoad()
        configureWithQuote()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func configureWithQuote() {
        guard let quote = quote else { return }

        let quoteText = quote.quote
        if quoteText.hasPrefix("\"") && quoteText.hasSuffix("\"") {
            quoteTextLabel.text = quoteText
        } else {
            quoteTextLabel.text = "\"\(quoteText)\""
        }

        authorLabel.text = "— \(quote.author)"

        interpretationTextLabel.text = quote.interpretation
        //DE LAS PREFERENCIAS
        updateThemes()

        configureLocation(quote.location)
    }

    private func updateThemes() {
        // borrar temas existentes
        themesStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        // añadir etiquetas de los temas
        let displayThemes = themes.isEmpty ? ["Passion", "Excellence", "Motivation"] : themes
        for theme in displayThemes.prefix(3) {
            let tagView = createThemeTag(title: theme)
            themesStackView.addArrangedSubview(tagView)
        }
    }

    private func createThemeTag(title: String) -> UIView {
        let container = UIView()
        container.backgroundColor = .white
        container.layer.cornerRadius = 16
        container.layer.borderWidth = 1
        container.layer.borderColor = primaryColor.cgColor
        container.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = primaryColor
        label.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(label)

        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -14),
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 8),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -8),
            container.heightAnchor.constraint(equalToConstant: 32)
        ])

        return container
    }

    private func configureLocation(_ location: String) {
        if location.isEmpty {
            locationNameLabel.text = "Stanford University"
            locationDetailsLabel.text = "Palo Alto, California"
            showLocationOnMap(latitude: 37.4275, longitude: -122.1697, title: "Stanford University")
        } else {
            let components = location.components(separatedBy: ", ")
            if components.count >= 2 {
                locationNameLabel.text = components[0]
                locationDetailsLabel.text = components.dropFirst().joined(separator: ", ")
            } else {
                locationNameLabel.text = location
                locationDetailsLabel.text = ""
            }
            geocodeLocation(location)
        }
    }

    private func geocodeLocation(_ address: String) {
        let searchRequest = MKLocalSearch.Request()
        searchRequest.naturalLanguageQuery = address

        let search = MKLocalSearch(request: searchRequest)
        search.start { [weak self] response, error in
            guard let self = self,
                  let mapItem = response?.mapItems.first else {
                self?.showLocationOnMap(latitude: 37.4275, longitude: -122.1697, title: address)
                return
            }
            let coordinate = mapItem.location.coordinate
            self.showLocationOnMap(latitude: coordinate.latitude, longitude: coordinate.longitude, title: address)
        }
    }

    private func showLocationOnMap(latitude: Double, longitude: Double, title: String) {
        let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        let region = MKCoordinateRegion(center: coordinate, latitudinalMeters: 5000, longitudinalMeters: 5000)
        mapView.setRegion(region, animated: false)

        let annotation = MKPointAnnotation()
        annotation.coordinate = coordinate
        annotation.title = title
        mapView.addAnnotation(annotation)
    }

    @IBAction func backButtonTapped(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }

    @IBAction func saveButtonTapped(_ sender: Any) {
        guard let quote = quote else { return }

        isSaved.toggle()

        let heartConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        let imageName = isSaved ? "heart.fill" : "heart"
        saveButton.setImage(UIImage(systemName: imageName, withConfiguration: heartConfig), for: .normal)

        UIView.animate(withDuration: 0.1, animations: {
            self.saveButton.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.saveButton.transform = .identity
            }
        }

        // Save to Supabase if liked
        if isSaved {
            SavedQuotesService.shared.saveQuote(quote) { [weak self] result in
                switch result {
                case .success:
                    print("QuoteDetails - Quote saved to Supabase")
                    let feedbackGenerator = UINotificationFeedbackGenerator()
                    feedbackGenerator.notificationOccurred(.success)
                case .failure(let error):
                    print("QuoteDetails - Error saving quote: \(error.localizedDescription)")
                    // Revert the save state on error
                    self?.isSaved = false
                    self?.saveButton.setImage(UIImage(systemName: "heart", withConfiguration: heartConfig), for: .normal)
                    self?.showSaveError(error.localizedDescription)
                }
            }
        } else {
            let feedbackGenerator = UINotificationFeedbackGenerator()
            feedbackGenerator.notificationOccurred(.warning)
        }
    }

    private func showSaveError(_ message: String) {
        let alert = UIAlertController(
            title: NSLocalizedString("error", comment: "Error alert title"),
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: NSLocalizedString("ok", comment: "OK button"), style: .default))
        present(alert, animated: true)
    }
}
