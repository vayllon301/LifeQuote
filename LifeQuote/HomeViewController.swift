//
//  HomeViewController.swift
//  LifeQuote
//
//  Created by Blanca Barrufet on 23/1/26.
//

import UIKit

final class HomeViewController: UIViewController {
  
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let titleLabel = UILabel()
    private let welcomeLabel = UILabel()
    private let quotesLabel = UILabel()
   
    private let primaryColor = UIColor(red: 0.36, green: 0.42, blue: 0.87, alpha: 1.0)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Title
        titleLabel.text = "Daily Inspiration"
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        titleLabel.textColor = .label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)
        
        // Welcome label
        let userName = AuthService.shared.currentUserEmail?.components(separatedBy: "@").first ?? "there"
        welcomeLabel.text = "Hello, \(userName)! 👋"
        welcomeLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        welcomeLabel.textColor = .label
        welcomeLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(welcomeLabel)
        
        // Quotes placeholder
        quotesLabel.text = "Your inspirational quotes will appear here"
        quotesLabel.font = .systemFont(ofSize: 16, weight: .regular)
        quotesLabel.textColor = .secondaryLabel
        quotesLabel.textAlignment = .center
        quotesLabel.numberOfLines = 0
        quotesLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(quotesLabel)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            welcomeLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            welcomeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            welcomeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            quotesLabel.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 60),
            quotesLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            quotesLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            quotesLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40),
        ])
    }
}
