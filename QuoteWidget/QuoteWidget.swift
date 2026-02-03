//
//  QuoteWidget.swift
//  QuoteWidget
//
//  Created by Blanca Barrufet on 15/12/25.
//

import WidgetKit
import SwiftUI

struct QuoteProvider: TimelineProvider {

    // identificador del grupo de apps - debe coincidir con el main app
    private let appGroupIdentifier = "group.edu.url.salle.lifequote"
    private let savedQuotesKey = "savedQuotes"

    func placeholder(in context: Context) -> QuoteEntry {
        QuoteEntry(
            date: Date(),
            quote: "The only way to do great work is to love what you do.",
            author: "Steve Jobs",
            isEmpty: false
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (QuoteEntry) -> Void) {
        let entry = getQuoteEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<QuoteEntry>) -> Void) {
        let entry = getQuoteEntry()

        // actualizar cada 30 minutos
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))

        completion(timeline)
    }

    private func getQuoteEntry() -> QuoteEntry {
        let quotes = loadCachedQuotes()

        if let randomQuote = quotes.randomElement() {
            return QuoteEntry(
                date: Date(),
                quote: randomQuote.quote,
                author: randomQuote.author ?? "Unknown",
                isEmpty: false
            )
        } else {
            return QuoteEntry(
                date: Date(),
                quote: "Save some quotes to see them here!",
                author: "",
                isEmpty: true
            )
        }
    }

    private func loadCachedQuotes() -> [CachedQuote] {
        guard let defaults = UserDefaults(suiteName: appGroupIdentifier),
              let data = defaults.data(forKey: savedQuotesKey) else {
            return []
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode([CachedQuote].self, from: data)
        } catch {
            print("QuoteWidget - Error decoding quotes: \(error)")
            return []
        }
    }
}


struct CachedQuote: Codable {
    let id: Int64
    let quote: String
    let author: String?
    let location: String?
    let interpretation: String?
    let user_id: UUID?
}

struct QuoteEntry: TimelineEntry {
    let date: Date
    let quote: String
    let author: String
    let isEmpty: Bool
}

struct QuoteWidgetEntryView: View {
    var entry: QuoteProvider.Entry
    @Environment(\.widgetFamily) var family

    private let primaryColor = Color(red: 0.36, green: 0.42, blue: 0.87)

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry, primaryColor: primaryColor)
        case .systemMedium:
            MediumWidgetView(entry: entry, primaryColor: primaryColor)
        case .systemLarge:
            LargeWidgetView(entry: entry, primaryColor: primaryColor)
        default:
            SmallWidgetView(entry: entry, primaryColor: primaryColor)
        }
    }
}

struct SmallWidgetView: View {
    let entry: QuoteEntry
    let primaryColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: "quote.opening")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(primaryColor)
                .cornerRadius(8)

            Spacer()

            if entry.isEmpty {
                Text(entry.quote)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                    .lineLimit(3)
            } else {
                Text("\"\(entry.quote)\"")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
                    .lineLimit(4)

                if !entry.author.isEmpty {
                    Text("— \(entry.author)")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

struct MediumWidgetView: View {
    let entry: QuoteEntry
    let primaryColor: Color

    var body: some View {
        HStack(spacing: 16) {
            VStack {
                Image(systemName: "quote.opening")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 48, height: 48)
                    .background(primaryColor)
                    .cornerRadius(12)
                Spacer()
            }

            VStack(alignment: .leading, spacing: 8) {
                if entry.isEmpty {
                    Text(entry.quote)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(3)
                } else {
                    Text("\"\(entry.quote)\"")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.primary)
                        .lineLimit(4)

                    Spacer()

                    if !entry.author.isEmpty {
                        HStack {
                            Rectangle()
                                .fill(primaryColor)
                                .frame(width: 3, height: 20)
                                .cornerRadius(1.5)

                            Text("— \(entry.author)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

struct LargeWidgetView: View {
    let entry: QuoteEntry
    let primaryColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "quote.opening")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(primaryColor)
                    .cornerRadius(10)

                Text("LifeQuote")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(primaryColor)

                Spacer()
            }

            Spacer()

            if entry.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "bookmark")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary.opacity(0.5))

                    Text(entry.quote)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
            } else {
                Text("\"\(entry.quote)\"")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.primary)
                    .lineLimit(6)

                Spacer()

                if !entry.author.isEmpty {
                    HStack {
                        Rectangle()
                            .fill(primaryColor)
                            .frame(width: 4, height: 24)
                            .cornerRadius(2)

                        Text("— \(entry.author)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()

            Text("Tap to open LifeQuote")
                .font(.system(size: 11))
                .foregroundColor(.secondary.opacity(0.6))
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

struct QuoteWidget: Widget {
    let kind: String = "QuoteWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteProvider()) { entry in
            if #available(iOS 17.0, *) {
                QuoteWidgetEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                QuoteWidgetEntryView(entry: entry)
                    .padding()
                    .background(Color(.systemBackground))
            }
        }
        .configurationDisplayName("Random Quote")
        .description("Displays a random quote from your saved quotes.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

#Preview(as: .systemSmall) {
    QuoteWidget()
} timeline: {
    QuoteEntry(date: .now, quote: "The only way to do great work is to love what you do.", author: "Steve Jobs", isEmpty: false)
}

#Preview(as: .systemMedium) {
    QuoteWidget()
} timeline: {
    QuoteEntry(date: .now, quote: "The only way to do great work is to love what you do.", author: "Steve Jobs", isEmpty: false)
}

#Preview(as: .systemLarge) {
    QuoteWidget()
} timeline: {
    QuoteEntry(date: .now, quote: "The only way to do great work is to love what you do.", author: "Steve Jobs", isEmpty: false)
}
