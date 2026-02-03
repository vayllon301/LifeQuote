//
//  QuoteService.swift
//  LifeQuote
//
//  Service for fetching quotes from the API
//

import Foundation

final class QuoteService {

    static let shared = QuoteService()

    //backend victor
    private let baseURL = "https://menteviva-bwc9ejdthjhsfecn.swedencentral-01.azurewebsites.net/quote"

    private init() {}


    func fetchQuotes(
        preferences: QuotePreferencesModel,
        completion: @escaping (Result<[Quote], Error>) -> Void
    ) {
        // construir el body de la request en JSON
        let request = QuoteRequest(
            description: preferences.idealQuoteDescription,
            interests: preferences.selectedThemes.map { $0.rawValue },
            style: preferences.selectedStyle.rawValue,
            language: preferences.selectedLanguage.rawValue
        )

        fetchQuotes(request: request, completion: completion)
    }

    func fetchQuotes(
        request: QuoteRequest,
        completion: @escaping (Result<[Quote], Error>) -> Void
    ) {
        guard let url = URL(string: baseURL) else {
            completion(.failure(QuoteServiceError.invalidURL))
            return
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
        urlRequest.timeoutInterval = 60

        do {
            let encoder = JSONEncoder()
            let jsonData = try encoder.encode(request)
            urlRequest.httpBody = jsonData

         //TEST VICTOR
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print("QuoteService - Request body: \(jsonString)")
            }
        } catch {
            print("QuoteService - Encoding error: \(error)")
            completion(.failure(QuoteServiceError.encodingError(error)))
            return
        }

        print("QuoteService - Making request to: \(url.absoluteString)")

        let task = URLSession.shared.dataTask(with: urlRequest) { data, response, error in
            if let error = error {
                print("QuoteService - Network error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    completion(.failure(QuoteServiceError.networkError(error)))
                }
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                print("QuoteService - Invalid response (not HTTP)")
                DispatchQueue.main.async {
                    completion(.failure(QuoteServiceError.invalidResponse))
                }
                return
            }

            print("QuoteService - Response status code: \(httpResponse.statusCode)")

            guard let data = data else {
                print("QuoteService - No data received")
                DispatchQueue.main.async {
                    completion(.failure(QuoteServiceError.noData))
                }
                return
            }

            // TEST VICTOR
            if let responseString = String(data: data, encoding: .utf8) {
                print("QuoteService - Raw response: \(responseString)")
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                print("QuoteService - Server error: \(httpResponse.statusCode)")
                DispatchQueue.main.async {
                    completion(.failure(QuoteServiceError.serverError(httpResponse.statusCode)))
                }
                return
            }

            do {
                let decoder = JSONDecoder()
                let quoteResponse = try decoder.decode(QuoteResponse.self, from: data)
                print("QuoteService - Successfully decoded \(quoteResponse.quotes.count) quotes")
                DispatchQueue.main.async {
                    completion(.success(quoteResponse.quotes))
                }
            } catch {
                print("QuoteService - Decoding error: \(error)")
                DispatchQueue.main.async {
                    completion(.failure(QuoteServiceError.decodingError(error)))
                }
            }
        }

        task.resume()
    }
}

enum QuoteServiceError: LocalizedError {
    case invalidURL
    case encodingError(Error)
    case networkError(Error)
    case invalidResponse
    case serverError(Int)
    case noData
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .encodingError(let error):
            return "Failed to encode request: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid server response"
        case .serverError(let code):
            return "Server error with status code: \(code)"
        case .noData:
            return "No data received from server"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        }
    }
}
