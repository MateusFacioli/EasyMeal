//
//  MenuModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import Foundation

struct MenuModel: Identifiable, Codable, Equatable {
    var id: String
    var sellerId: String
    var name: String
    var description: String?
    var items: [MenuItem]
    var categories: [String]
    var isActive: Bool
    var lastUpdated: Date

    var availableItemsCount: Int {
        items.filter { $0.isAvailable }.count
    }

    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Cardápio Principal" : trimmed
    }

    var displayCategories: [String] {
        let itemCategories = items
            .map { $0.category.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let combined = Set(categories.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }).union(itemCategories)
        return combined.sorted()
    }

    init(
        id: String = UUID().uuidString,
        sellerId: String,
        name: String = "Cardápio Principal",
        description: String? = nil,
        items: [MenuItem] = [],
        categories: [String] = [],
        isActive: Bool = true,
        lastUpdated: Date = Date()
    ) {
        self.id = id
        self.sellerId = sellerId
        self.name = name
        self.description = description
        self.items = items
        self.categories = categories
        self.isActive = isActive
        self.lastUpdated = lastUpdated
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        sellerId = try container.decodeIfPresent(String.self, forKey: .sellerId) ?? ""
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? "Cardápio Principal"
        description = try container.decodeIfPresent(String.self, forKey: .description)
        items = try container.decodeIfPresent([MenuItem].self, forKey: .items) ?? []
        categories = try container.decodeIfPresent([String].self, forKey: .categories) ?? []
        isActive = try container.decodeIfPresent(Bool.self, forKey: .isActive) ?? true
        lastUpdated = try container.decodeIfPresent(Date.self, forKey: .lastUpdated) ?? Date()
    }

    enum CodingKeys: String, CodingKey {
        case id, sellerId, name, description, items, categories, isActive, lastUpdated
    }

    static func == (lhs: MenuModel, rhs: MenuModel) -> Bool {
        lhs.id == rhs.id &&
        lhs.sellerId == rhs.sellerId &&
        lhs.name == rhs.name &&
        lhs.description == rhs.description &&
        lhs.items == rhs.items &&
        lhs.categories == rhs.categories &&
        lhs.isActive == rhs.isActive
    }
}

struct MenuItem: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    var name: String
    var description: String
    var price: Double
    var category: String
    var imageURLs: [String]
    var isAvailable: Bool
    var preparationTime: Int// in minutes
    var ingredients: [String]?

    var formattedPrice: String {
        price.formattedAsCurrency
    }

    var primaryImageURL: String? {
        imageURLs.first(where: { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
    }

    init(
        id: String = UUID().uuidString,
        name: String,
        description: String,
        price: Double,
        category: String,
        imageURLs: [String] = [],
        isAvailable: Bool = true,
        preparationTime: Int = 15,
        ingredients: [String]? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.price = price
        self.category = category
        self.imageURLs = imageURLs
        self.isAvailable = isAvailable
        self.preparationTime = preparationTime
        self.ingredients = ingredients
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
        price = try container.decodeIfPresent(Double.self, forKey: .price) ?? 0.0
        category = try container.decodeIfPresent(String.self, forKey: .category) ?? "Outros"
        imageURLs = try container.decodeIfPresent([String].self, forKey: .imageURLs) ?? []
        isAvailable = try container.decodeIfPresent(Bool.self, forKey: .isAvailable) ?? true
        preparationTime = try container.decodeIfPresent(Int.self, forKey: .preparationTime) ?? 15
        ingredients = try container.decodeIfPresent([String].self, forKey: .ingredients)
    }

    enum CodingKeys: String, CodingKey {
        case id, name, description, price, category
        case imageURLs, isAvailable, preparationTime, ingredients
    }
}
