//
//  SharedQuotesManager.swift
//  LifeQuote
//
//  Manages shared quote data between the app and widget using App Groups
//

import Foundation
import WidgetKit

final class SharedQuotesManager {

    static let shared = SharedQuotesManager()

    private let appGroupIdentifier = "group.edu.url.salle.lifequote"
    private let savedQuotesKey = "savedQuotes"

    private var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupIdentifier)
    }

    private init() {}

    func cacheQuotes(_ quotes: [SavedQuote]) {
        guard let defaults = sharedDefaults else {
            print("SharedQuotesManager - Failed to access shared UserDefaults. Make sure App Groups is enabled.")
            return
        }

        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(quotes)
            defaults.set(data, forKey: savedQuotesKey)
            defaults.synchronize()
            print("SharedQuotesManager - Cached \(quotes.count) quotes")

            // Refresh the widget to show updated quotes
            WidgetCenter.shared.reloadTimelines(ofKind: "QuoteWidget")
            print("SharedQuotesManager - Triggered widget refresh")
        } catch {
            print("SharedQuotesManager - Error encoding quotes: \(error)")
        }
    }

    func addQuoteToCache(_ quote: SavedQuote) {
        var quotes = loadCachedQuotes()
        quotes.insert(quote, at: 0)
        cacheQuotes(quotes)
    }

    func loadCachedQuotes() -> [SavedQuote] {
        guard let defaults = sharedDefaults,
              let data = defaults.data(forKey: savedQuotesKey) else {
            print("SharedQuotesManager - No cached quotes found")
            return []
        }

        do {
            let decoder = JSONDecoder()
            let quotes = try decoder.decode([SavedQuote].self, from: data)
            print("SharedQuotesManager - Loaded \(quotes.count) cached quotes")
            return quotes
        } catch {
            print("SharedQuotesManager - Error decoding quotes: \(error)")
            return []
        }
    }

    func getRandomQuote() -> SavedQuote? {
        let quotes = loadCachedQuotes()
        return quotes.randomElement()
    }

    func clearCache() {
        sharedDefaults?.removeObject(forKey: savedQuotesKey)
        sharedDefaults?.synchronize()
        print("SharedQuotesManager - Cache cleared")
    }
}

struct WidgetQuote: Codable {
    let quote: String
    let author: String

    init(from savedQuote: SavedQuote) {
        self.quote = savedQuote.quote
        self.author = savedQuote.author ?? "Unknown"
    }

    init(quote: String, author: String) {
        self.quote = quote
        self.author = author
    }

    static let placeholder = WidgetQuote(
        quote: "The only way to do great work is to love what you do.",
        author: "Steve Jobs"
    )
}
