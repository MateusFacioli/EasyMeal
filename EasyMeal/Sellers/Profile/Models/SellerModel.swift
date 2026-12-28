//
//  SellerModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import Foundation
import CoreLocation

struct Seller: Identifiable, Codable, Equatable {
    var id: String
    var userId: String
    var businessName: String
    var description: String?
    var isOnline: Bool
    var distance: Double?
    var currentLocation: Location?
    var schedules: [Schedule]?
    var menuId: String?
    var menuIds: [String]?
    var rating: Double?
    var totalReviews: Int?
    var isAvailableNow: Bool
    var profileImageURL: String?
    
    var safeDescription: String {
        return description ?? ""
    }
        
    var safeRating: Double {
        return rating ?? 0.0
    }
        
    var safeTotalReviews: Int {
        return totalReviews ?? 0
    }
        
    var safeSchedules: [Schedule] {
        return schedules ?? []
    }
    
    var formattedRating: String {
        return String(format: "%.1f", safeRating)
    }
    
    var hasSchedules: Bool {
        return !safeSchedules.isEmpty
    }
    
    var hasMenu: Bool {
        return menuId != nil || !(menuIds?.isEmpty ?? true)
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(String.self, forKey: .id)
        userId = try container.decodeIfPresent(String.self, forKey: .userId) ?? id
        businessName = try container.decodeIfPresent(String.self, forKey: .businessName) ?? "Sem nome"
        description = try container.decodeIfPresent(String.self, forKey: .description)
        isOnline = try container.decodeIfPresent(Bool.self, forKey: .isOnline) ?? false
        distance = try container.decodeIfPresent(Double.self, forKey: .distance)
        currentLocation = try container.decodeIfPresent(Location.self, forKey: .currentLocation)
        schedules = try container.decodeIfPresent([Schedule].self, forKey: .schedules)
        menuId = try container.decodeIfPresent(String.self, forKey: .menuId)
        menuIds = try container.decodeIfPresent([String].self, forKey: .menuIds)
        rating = try container.decodeIfPresent(Double.self, forKey: .rating)
        totalReviews = try container.decodeIfPresent(Int.self, forKey: .totalReviews)
        isAvailableNow = try container.decodeIfPresent(Bool.self, forKey: .isAvailableNow) ?? false
        profileImageURL = try container.decodeIfPresent(String.self, forKey: .profileImageURL)
    }
       
       init(id: String, userId: String, businessName: String, description: String? = nil, isOnline: Bool = false, distance: Double? = nil, currentLocation: Location? = nil, schedules: [Schedule]? = nil, menuId: String? = nil, menuIds: [String]? = nil, rating: Double? = nil, totalReviews: Int? = nil, isAvailableNow: Bool = false, profileImageURL: String? = nil
       ) {
           self.id = id
           self.userId = userId
           self.businessName = businessName
           self.description = description
           self.isOnline = isOnline
           self.distance = distance
           self.currentLocation = currentLocation
           self.schedules = schedules
           self.menuId = menuId
           self.menuIds = menuIds
           self.rating = rating
           self.totalReviews = totalReviews
           self.isAvailableNow = isAvailableNow
           self.profileImageURL = profileImageURL
       }
       
    enum CodingKeys: String, CodingKey {
        case id, userId, businessName, description, isOnline
        case distance, currentLocation, schedules, menuId, menuIds
        case rating, totalReviews, isAvailableNow, profileImageURL
    }
    
    static func == (lhs: Seller, rhs: Seller) -> Bool {
        return lhs.id == rhs.id
    }
}

struct Schedule: Identifiable, Codable {
    var id: String
    var dayOfWeek: Int // 1-7 (Sunday-Saturday)
    var startTime: Date
    var endTime: Date
    var location: Location
    var isActive: Bool
    
    var dayName: String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "pt_BR")
        return dateFormatter.weekdaySymbols[dayOfWeek - 1]
    }
}

struct Location: Identifiable, Codable {
    var id = UUID()
    var latitude: Double
    var longitude: Double
    var address: String?
    var placeName: String?
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    enum CodingKeys: String, CodingKey {
        case latitude, longitude, address, placeName
    }
}
