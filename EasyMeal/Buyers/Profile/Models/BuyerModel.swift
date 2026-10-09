//
//  BuyerModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import Foundation

struct Buyer: Identifiable, Codable {
    var id: String
    var userId: String
    var favoriteSellerIds: [String]?
    var searchRadius: Double?
    var notificationPreferences: NotificationPreferences?
    var profileImageURL: String?
    
    init(id: String = "",
         userId: String = "",
         favoriteSellerIds: [String]? = nil,
         searchRadius: Double? = 1000,
         notificationPreferences: NotificationPreferences? = nil,
         profileImageURL: String? = nil) {
        self.id = id
        self.userId = userId
        self.favoriteSellerIds = favoriteSellerIds
        self.searchRadius = searchRadius
        self.notificationPreferences = notificationPreferences
        self.profileImageURL = profileImageURL
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(String.self, forKey: .id)
        userId = try container.decodeIfPresent(String.self, forKey: .userId) ?? id
        favoriteSellerIds = try container.decodeIfPresent([String].self, forKey: .favoriteSellerIds)
        searchRadius = try container.decodeIfPresent(Double.self, forKey: .searchRadius) ?? 1000
        notificationPreferences = try container.decodeIfPresent(NotificationPreferences.self, forKey: .notificationPreferences)
        profileImageURL = try container.decodeIfPresent(String.self, forKey: .profileImageURL)
    }
    
    enum CodingKeys: String, CodingKey {
        case id, userId, favoriteSellerIds, searchRadius
        case notificationPreferences, profileImageURL
    }
}

struct NotificationPreferences: Codable {
    var favoriteSellerOnline: Bool = true
    var newOffersNearby: Bool = true
    var orderUpdates: Bool = true
    var promotions: Bool = true
    
    init(favoriteSellerOnline: Bool = true,
         newOffersNearby: Bool = true,
         orderUpdates: Bool = true,
         promotions: Bool = true) {
        self.favoriteSellerOnline = favoriteSellerOnline
        self.newOffersNearby = newOffersNearby
        self.orderUpdates = orderUpdates
        self.promotions = promotions
    }
}
