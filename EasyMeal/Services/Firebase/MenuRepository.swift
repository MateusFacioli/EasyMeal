//
//  MenuRepository.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 28/12/26.
//

import Combine
import Foundation
import UIKit

protocol MenuRepositoryProtocol {
    func fetchMenus(for sellerId: String) -> AnyPublisher<[MenuModel], Error>
    func saveMenu(_ menu: MenuModel, allMenus: [MenuModel]) -> AnyPublisher<MenuModel, Error>
    func deleteMenu(sellerId: String, menuId: String, remainingMenus: [MenuModel]) -> AnyPublisher<Void, Error>
    func uploadItemImages(
        _ images: [UIImage],
        sellerId: String,
        menuId: String,
        itemId: String
    ) -> AnyPublisher<[String], Error>
}

final class MenuRepository: MenuRepositoryProtocol {
    private let databaseService: DatabaseServiceProtocol
    private let storageService: StorageServiceProtocol

    init(
        databaseService: DatabaseServiceProtocol = DatabaseService(),
        storageService: StorageServiceProtocol = StorageService()
    ) {
        self.databaseService = databaseService
        self.storageService = storageService
    }

    static func menusPath(sellerId: String) -> String {
        "\(Constants.FirebasePaths.menus)/\(sellerId)"
    }

    static func menuPath(sellerId: String, menuId: String) -> String {
        "\(Constants.FirebasePaths.menus)/\(sellerId)/\(menuId)"
    }

    static func legacyMenuPath(menuId: String) -> String {
        "\(Constants.FirebasePaths.menus)/\(menuId)"
    }

    static func itemImagePath(sellerId: String, menuId: String, itemId: String, imageId: String = UUID().uuidString) -> String {
        "\(Constants.FirebasePaths.menuItems)/\(sellerId)/\(menuId)/\(itemId)/\(imageId).jpg"
    }

    func fetchMenus(for sellerId: String) -> AnyPublisher<[MenuModel], Error> {
        let currentMenusPublisher: AnyPublisher<[MenuModel], Error> = databaseService
            .fetchAll(path: Self.menusPath(sellerId: sellerId))
            .map { (menus: [MenuModel]) in
                menus.filter { $0.sellerId.isEmpty || $0.sellerId == sellerId }
            }
            .catch { _ in Just([]).setFailureType(to: Error.self) }
            .eraseToAnyPublisher()

        let profilePublisher: AnyPublisher<SellerProfileRecord?, Never> = databaseService
            .fetch(path: SellerRepository.profilePath(userId: sellerId))
            .map { (profile: SellerProfileRecord) -> SellerProfileRecord? in profile }
            .catch { _ in Just(nil) }
            .eraseToAnyPublisher()

        return Publishers.Zip(currentMenusPublisher, profilePublisher.setFailureType(to: Error.self))
            .flatMap { [weak self] currentMenus, profile -> AnyPublisher<[MenuModel], Error> in
                guard let self else {
                    return Just(currentMenus).setFailureType(to: Error.self).eraseToAnyPublisher()
                }

                let existingIds = Set(currentMenus.map { $0.id })
                var candidateLegacyIds: [String] = []
                if let menuIds = profile?.menuIds {
                    candidateLegacyIds.append(contentsOf: menuIds)
                }
                if let legacyMenuId = profile?.menuId, !legacyMenuId.isEmpty {
                    candidateLegacyIds.append(legacyMenuId)
                }

                let missingIds = Array(Set(candidateLegacyIds)).filter { !existingIds.contains($0) && !$0.isEmpty }
                guard !missingIds.isEmpty else {
                    let sorted = Self.sortMenus(currentMenus)
                    return Just(sorted).setFailureType(to: Error.self).eraseToAnyPublisher()
                }

                let legacyPublishers = missingIds.map { menuId in
                    self.databaseService
                        .fetch(path: Self.legacyMenuPath(menuId: menuId))
                        .map { (menu: MenuModel) -> MenuModel? in
                            if menu.sellerId.isEmpty || menu.sellerId == sellerId {
                                var normalized = menu
                                normalized.sellerId = sellerId
                                return normalized
                            }
                            return nil
                        }
                        .catch { _ in Just(nil) }
                        .eraseToAnyPublisher()
                }

                return Publishers.MergeMany(legacyPublishers)
                    .collect()
                    .map { fetchedLegacy in
                        var byId: [String: MenuModel] = [:]
                        for menu in fetchedLegacy.compactMap({ $0 }) {
                            byId[menu.id] = menu
                        }
                        for menu in currentMenus {
                            byId[menu.id] = menu
                        }
                        return Self.sortMenus(Array(byId.values))
                    }
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }

    func saveMenu(_ menu: MenuModel, allMenus: [MenuModel]) -> AnyPublisher<MenuModel, Error> {
        var normalizedMenu = menu
        normalizedMenu.name = menu.displayName
        normalizedMenu.categories = menu.displayCategories
        normalizedMenu.lastUpdated = Date()

        var mergedById = Dictionary(uniqueKeysWithValues: allMenus.map { ($0.id, $0) })
        mergedById[normalizedMenu.id] = normalizedMenu
        let updatedMenus = Self.sortMenus(Array(mergedById.values))

        let menuIds = updatedMenus.map { $0.id }
        let primaryMenuId = updatedMenus.first(where: { $0.isActive })?.id ?? menuIds.first

        var profileUpdate: [String: Any] = ["menuIds": menuIds]
        if let primaryMenuId {
            profileUpdate["menuId"] = primaryMenuId
        }

        let savePath = Self.menuPath(sellerId: normalizedMenu.sellerId, menuId: normalizedMenu.id)
        let profilePath = SellerRepository.profilePath(userId: normalizedMenu.sellerId)

        return databaseService.save(normalizedMenu, path: savePath)
            .flatMap { [weak self] _ -> AnyPublisher<MenuModel, Error> in
                guard let self else {
                    return Just(normalizedMenu).setFailureType(to: Error.self).eraseToAnyPublisher()
                }
                return self.databaseService.update(path: profilePath, data: profileUpdate)
                    .map { normalizedMenu }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }

    func deleteMenu(sellerId: String, menuId: String, remainingMenus: [MenuModel]) -> AnyPublisher<Void, Error> {
        let filteredMenus = Self.sortMenus(remainingMenus.filter { $0.id != menuId })
        let menuIds = filteredMenus.map { $0.id }
        let primaryMenuId = filteredMenus.first(where: { $0.isActive })?.id ?? menuIds.first

        let profileUpdate: [String: Any] = [
            "menuIds": menuIds.isEmpty ? NSNull() : menuIds,
            "menuId": primaryMenuId ?? NSNull()
        ]

        let path = Self.menuPath(sellerId: sellerId, menuId: menuId)
        let legacyPath = Self.legacyMenuPath(menuId: menuId)
        let profilePath = SellerRepository.profilePath(userId: sellerId)

        let deletePrimary = databaseService.delete(path: path)
            .catch { _ in Just(()).setFailureType(to: Error.self) }
        let deleteLegacy = databaseService.delete(path: legacyPath)
            .catch { _ in Just(()).setFailureType(to: Error.self) }

        return Publishers.Zip(deletePrimary, deleteLegacy)
            .flatMap { [weak self] _ -> AnyPublisher<Void, Error> in
                guard let self else {
                    return Just(()).setFailureType(to: Error.self).eraseToAnyPublisher()
                }
                return self.databaseService.update(path: profilePath, data: profileUpdate)
            }
            .eraseToAnyPublisher()
    }

    func uploadItemImages(
        _ images: [UIImage],
        sellerId: String,
        menuId: String,
        itemId: String
    ) -> AnyPublisher<[String], Error> {
        guard !images.isEmpty else {
            return Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
        }

        let uploadPublishers = images.enumerated().map { index, image in
            let imagePath = Self.itemImagePath(sellerId: sellerId, menuId: menuId, itemId: itemId)
            return storageService.uploadImage(image, path: imagePath)
                .map { url in (index, url) }
                .eraseToAnyPublisher()
        }

        return Publishers.MergeMany(uploadPublishers)
            .collect()
            .map { indexedURLs in
                indexedURLs
                    .sorted { $0.0 < $1.0 }
                    .map { $0.1 }
            }
            .eraseToAnyPublisher()
    }

    private static func sortMenus(_ menus: [MenuModel]) -> [MenuModel] {
        menus.sorted {
            if $0.isActive != $1.isActive {
                return $0.isActive && !$1.isActive
            }
            return $0.lastUpdated > $1.lastUpdated
        }
    }
}
