//
//  Notification+Extensions.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 03/07/26.
//

import Foundation

extension Notification.Name {
    static let didLogin = Notification.Name("didLogin")
    static let didDeleteAccount = Notification.Name("didDeleteAccount")
    static let refreshBuyerProfile = Notification.Name("RefreshBuyerProfile")
    static let sellerDidBecomeOnline = Notification.Name("sellerDidBecomeOnline")
    static let sellerAvailabilityChanged = Notification.Name("sellerAvailabilityChanged")
    static let sellerAvailabilityRestored = Notification.Name("sellerAvailabilityRestored")
    static let searchResultsUpdated = Notification.Name("searchResultsUpdated")
    static let menuSaved = Notification.Name("MenuSaved")
    static let orderCreated = Notification.Name("orderCreated")
}
