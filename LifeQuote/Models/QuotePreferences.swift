//
//  QuotePreferences.swift
//  LifeQuote
//
//  Data model for user quote preferences
//

import Foundation
import CoreData

enum QuoteStyle: String, CaseIterable, Codable {
    case inspirational = "Inspirational"
    case philosophical = "Philosophical"
    case humorous = "Humorous"
    case wisdom = "Wisdom"
}

enum QuoteTheme: String, CaseIterable, Codable {
    case motivation = "Motivation"
    case leadership = "Leadership"
    case love = "Love"
    case success = "Success"
    case happiness = "Happiness"
    case life = "Life"
}

enum QuoteLanguage: String, CaseIterable, Codable {
    case english = "English"
    case spanish = "Español"
}

struct QuotePreferencesModel: Codable {
    var idealQuoteDescription: String
    var selectedStyle: QuoteStyle
    var selectedThemes: Set<QuoteTheme>
    var selectedLanguage: QuoteLanguage
    
    init(
        idealQuoteDescription: String = "",
        selectedStyle: QuoteStyle = .inspirational,
        selectedThemes: Set<QuoteTheme> = [.motivation],
        selectedLanguage: QuoteLanguage = .english
    ) {
        self.idealQuoteDescription = idealQuoteDescription
        self.selectedStyle = selectedStyle
        self.selectedThemes = selectedThemes
        self.selectedLanguage = selectedLanguage
    }
}

final class PreferencesStore {
    static let shared = PreferencesStore()
    
    private let container: NSPersistentContainer
    private let entityName = "QuotePreferencesEntity"
    
    private init() {
        // Create managed object model programmatically
        let model = NSManagedObjectModel()
        
        // Define entity
        let entity = NSEntityDescription()
        entity.name = entityName
        entity.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
        
        // Define attributes
        let idealQuoteDesc = NSAttributeDescription()
        idealQuoteDesc.name = "idealQuoteDescription"
        idealQuoteDesc.attributeType = .stringAttributeType
        idealQuoteDesc.isOptional = true
        
        let selectedStyle = NSAttributeDescription()
        selectedStyle.name = "selectedStyle"
        selectedStyle.attributeType = .stringAttributeType
        selectedStyle.isOptional = true
        
        let selectedThemes = NSAttributeDescription()
        selectedThemes.name = "selectedThemes"
        selectedThemes.attributeType = .transformableAttributeType
        selectedThemes.valueTransformerName = NSValueTransformerName.secureUnarchiveFromDataTransformerName.rawValue
        selectedThemes.isOptional = true
        
        let selectedLanguage = NSAttributeDescription()
        selectedLanguage.name = "selectedLanguage"
        selectedLanguage.attributeType = .stringAttributeType
        selectedLanguage.isOptional = true
        
        let userId = NSAttributeDescription()
        userId.name = "userId"
        userId.attributeType = .stringAttributeType
        userId.isOptional = true
        
        entity.properties = [idealQuoteDesc, selectedStyle, selectedThemes, selectedLanguage, userId]
        model.entities = [entity]
        
        // Create container
        container = NSPersistentContainer(name: "QuotePreferences", managedObjectModel: model)
        container.loadPersistentStores { _, error in
            if let error = error {
                print("CoreData error: \(error.localizedDescription)")
            }
        }
    }
    
    
    func savePreferences(_ preferences: QuotePreferencesModel, userId: String? = nil) {
        let context = container.viewContext
        
        // Delete existing preferences for this user
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: entityName)
        if let userId = userId {
            fetchRequest.predicate = NSPredicate(format: "userId == %@", userId)
        }
        
        do {
            let existing = try context.fetch(fetchRequest)
            existing.forEach { context.delete($0) }
        } catch {
            print("Error fetching existing preferences: \(error)")
        }
        
        // Create new preferences
        guard let entity = NSEntityDescription.entity(forEntityName: entityName, in: context) else { return }
        let prefsObject = NSManagedObject(entity: entity, insertInto: context)
        
        prefsObject.setValue(preferences.idealQuoteDescription, forKey: "idealQuoteDescription")
        prefsObject.setValue(preferences.selectedStyle.rawValue, forKey: "selectedStyle")
        
        // Convert themes to array of strings
        let themesArray = preferences.selectedThemes.map { $0.rawValue } as NSArray
        prefsObject.setValue(themesArray, forKey: "selectedThemes")
        
        prefsObject.setValue(preferences.selectedLanguage.rawValue, forKey: "selectedLanguage")
        prefsObject.setValue(userId, forKey: "userId")
        
        do {
            try context.save()
        } catch {
            print("Error saving preferences: \(error)")
        }
    }
    
    func loadPreferences(userId: String? = nil) -> QuotePreferencesModel {
        let context = container.viewContext
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: entityName)
        
        if let userId = userId {
            fetchRequest.predicate = NSPredicate(format: "userId == %@", userId)
        }
        fetchRequest.fetchLimit = 1
        
        do {
            guard let result = try context.fetch(fetchRequest).first else {
                return QuotePreferencesModel()
            }
            
            let idealQuote = result.value(forKey: "idealQuoteDescription") as? String ?? ""
            let styleRaw = result.value(forKey: "selectedStyle") as? String ?? QuoteStyle.inspirational.rawValue
            let style = QuoteStyle(rawValue: styleRaw) ?? .inspirational
            
            var themes: Set<QuoteTheme> = []
            if let themesArray = result.value(forKey: "selectedThemes") as? [String] {
                themes = Set(themesArray.compactMap { QuoteTheme(rawValue: $0) })
            }
            if themes.isEmpty {
                themes = [.motivation]
            }
            
            let languageRaw = result.value(forKey: "selectedLanguage") as? String ?? QuoteLanguage.english.rawValue
            let language = QuoteLanguage(rawValue: languageRaw) ?? .english
            
            return QuotePreferencesModel(
                idealQuoteDescription: idealQuote,
                selectedStyle: style,
                selectedThemes: themes,
                selectedLanguage: language
            )
        } catch {
            print("Error loading preferences: \(error)")
            return QuotePreferencesModel()
        }
    }
    
    func deletePreferences(userId: String? = nil) {
        let context = container.viewContext
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: entityName)
        
        if let userId = userId {
            fetchRequest.predicate = NSPredicate(format: "userId == %@", userId)
        }
        
        do {
            let results = try context.fetch(fetchRequest)
            results.forEach { context.delete($0) }
            try context.save()
        } catch {
            print("Error deleting preferences: \(error)")
        }
    }
}
