//
//  SavedQuotesService.swift
//  LifeQuote
//
//  Service for saving and fetching quotes from Supabase
//

import Foundation
import Supabase

final class SavedQuotesService {

    static let shared = SavedQuotesService()

    private let tableName = "Quote"
    private var client: SupabaseClient { SupabaseManager.shared.client }

    private init() {}

    func saveQuote(_ quote: Quote, completion: @escaping (Result<Void, Error>) -> Void) {
        Task {
            do {
                let userId = client.auth.currentUser?.id

                let savedQuote = SavedQuoteInsert(from: quote, userId: userId)
                //mandar en supabase
                try await client
                    .from(tableName)
                    .insert(savedQuote)
                    .execute()

                print("SavedQuotesService - Quote saved successfully")

                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                print("SavedQuotesService - Error saving quote: \(error)")
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    func saveQuote(_ quote: Quote) async throws {
        let userId = client.auth.currentUser?.id
        let savedQuote = SavedQuoteInsert(from: quote, userId: userId)

        try await client
            .from(tableName)
            .insert(savedQuote)
            .execute()

        print("SavedQuotesService - Quote saved successfully")
    }

    func fetchSavedQuotes(completion: @escaping (Result<[SavedQuote], Error>) -> Void) {
        Task {
            do {
                guard let userId = client.auth.currentUser?.id else {
                    throw SavedQuotesError.notAuthenticated
                }

                let quotes: [SavedQuote] = try await client
                    .from(tableName)
                    .select()
                    .eq("user_id", value: userId.uuidString)
                    .order("id", ascending: false)
                    .execute()
                    .value

                print("SavedQuotesService - Fetched \(quotes.count) saved quotes")

                // guardar quotes en cache para el widget
                SharedQuotesManager.shared.cacheQuotes(quotes)

                DispatchQueue.main.async {
                    completion(.success(quotes))
                }
            } catch {
                print("SavedQuotesService - Error fetching quotes: \(error)")
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    func fetchSavedQuotes() async throws -> [SavedQuote] {
        guard let userId = client.auth.currentUser?.id else {
            throw SavedQuotesError.notAuthenticated
        }

        let quotes: [SavedQuote] = try await client
            .from(tableName)
            .select()
            .eq("user_id", value: userId.uuidString)
            .order("id", ascending: false)
            .execute()
            .value

        print("SavedQuotesService - Fetched \(quotes.count) saved quotes")

        // guardar quotes en cache para el widget
        SharedQuotesManager.shared.cacheQuotes(quotes)

        return quotes
    }


    func deleteQuote(id: Int64, completion: @escaping (Result<Void, Error>) -> Void) {
        Task {
            do {
                try await client
                    .from(tableName)
                    .delete()
                    .eq("id", value: String(id))
                    .execute()

                print("SavedQuotesService - Quote deleted successfully")

                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                print("SavedQuotesService - Error deleting quote: \(error)")
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    func isQuoteSaved(_ quoteText: String, completion: @escaping (Result<Bool, Error>) -> Void) {
        Task {
            do {
                guard let userId = client.auth.currentUser?.id else {
                    DispatchQueue.main.async {
                        completion(.success(false))
                    }
                    return
                }

                let quotes: [SavedQuote] = try await client
                    .from(tableName)
                    .select()
                    .eq("user_id", value: userId.uuidString)
                    .eq("quote", value: quoteText)
                    .execute()
                    .value

                DispatchQueue.main.async {
                    completion(.success(!quotes.isEmpty))
                }
            } catch {
                print("SavedQuotesService - Error checking quote: \(error)")
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
}

enum SavedQuotesError: LocalizedError {
    case notAuthenticated
    case saveFailed
    case fetchFailed

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "You must be signed in to save quotes"
        case .saveFailed:
            return "Failed to save quote"
        case .fetchFailed:
            return "Failed to fetch saved quotes"
        }
    }
}
