//
//  SavedQuote.swift
//  LifeQuote
//
//  Model for saved quotes in Supabase
//

import Foundation

struct SavedQuoteInsert: Encodable {
    let quote: String
    let author: String?
    let location: String?
    let interpretation: String?
    let user_id: UUID?

    init(from quote: Quote, userId: UUID?) {
        self.quote = quote.quote
        self.author = quote.author.isEmpty ? nil : quote.author
        self.location = quote.location.isEmpty ? nil : quote.location
        self.interpretation = quote.interpretation.isEmpty ? nil : quote.interpretation
        self.user_id = userId
    }
}

struct SavedQuote: Codable, Identifiable {
    let id: Int64
    let quote: String
    let author: String?
    let location: String?
    let interpretation: String?
    let user_id: UUID?

    func toQuote() -> Quote {
        Quote(
            quote: quote,
            author: author ?? "Unknown",
            location: location ?? "",
            interpretation: interpretation ?? ""
        )
    }
}
