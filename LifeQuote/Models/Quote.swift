//
//  Quote.swift
//  LifeQuote
//
//  Data model for quotes from the API
//

import Foundation

struct QuoteRequest: Codable, Sendable {
    let description: String
    let interests: [String]
    let style: String
    let language: String
}

struct QuoteResponse: Codable, Sendable {
    let quotes: [Quote]
}

struct Quote: Codable, Sendable {
    let quote: String
    let author: String
    let location: String
    let interpretation: String
}
