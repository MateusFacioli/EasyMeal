//
//  SellerRepository.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/12/26.
//

import Foundation
import Combine

protocol SellerRepositoryProtocol {
    func fetchSeller(userId: String) -> AnyPublisher<Seller, Error>
}

final class SellerRepository: SellerRepositoryProtocol {
    private let databaseService: DatabaseServiceProtocol

    init(databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.databaseService = databaseService
    }

    func fetchSeller(userId: String) -> AnyPublisher<Seller, Error> {
        let profilePath = Self.profilePath(userId: userId)
        let configsPath = Self.configsPath(userId: userId)

        let currentStructure = Publishers.Zip(
            databaseService.fetch(path: profilePath) as AnyPublisher<SellerProfileRecord, Error>,
            databaseService.fetch(path: configsPath) as AnyPublisher<SellerConfigsRecord, Error>
        )
        .map { profile, configs in
            Self.makeSeller(userId: userId, profile: profile, configs: configs)
        }
        .eraseToAnyPublisher()

        return currentStructure
            .catch { [weak self] _ -> AnyPublisher<Seller, Error> in
                guard let self else {
                    return Fail(error: SellerRepositoryError.unavailable).eraseToAnyPublisher()
                }
                return self.migrateLegacySeller(userId: userId)
            }
            .eraseToAnyPublisher()
    }

    private func migrateLegacySeller(userId: String) -> AnyPublisher<Seller, Error> {
        let legacyPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)/sellerProfile"

        return databaseService.fetch(path: legacyPath)
            .flatMap { [weak self] (legacySeller: Seller) -> AnyPublisher<Seller, Error> in
                guard let self else {
                    return Fail(error: SellerRepositoryError.unavailable).eraseToAnyPublisher()
                }

                let profileData: [String: Any] = [
                    "name": legacySeller.businessName,
                    "businessName": legacySeller.businessName,
                    "userType": UserType.seller.rawValue
                ]

                var configsData: [String: Any] = [
                    "isOnline": legacySeller.isOnline,
                    "isAvailableNow": legacySeller.isAvailableNow
                ]

                if let location = legacySeller.currentLocation {
                    configsData["currentLocation"] = [
                        "latitude": location.latitude,
                        "longitude": location.longitude,
                        "address": location.address ?? "",
                        "placeName": location.placeName ?? ""
                    ]
                }

                let profilePath = Self.profilePath(userId: userId)
                let configsPath = Self.configsPath(userId: userId)

                let legacyRootPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)"
                let cleanupData: [String: Any] = [
                    "id": NSNull(),
                    "userId": NSNull(),
                    "businessName": NSNull(),
                    "cpf_cnpj": NSNull(),
                    "createdAt": NSNull(),
                    "currentLocation": NSNull(),
                    "email": NSNull(),
                    "isPhoneVerified": NSNull(),
                    "name": NSNull(),
                    "phone": NSNull(),
                    "userType": NSNull()
                ]

                return Publishers.Zip(
                    self.databaseService.update(path: profilePath, data: profileData),
                    self.databaseService.update(path: configsPath, data: configsData)
                )
                .flatMap { _ in
                    Publishers.Zip(
                        self.databaseService.delete(path: legacyPath),
                        self.databaseService.update(path: legacyRootPath, data: cleanupData)
                    )
                }
                .map { _ in legacySeller }
                .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }

    private static func makeSeller(
        userId: String,
        profile: SellerProfileRecord,
        configs: SellerConfigsRecord
    ) -> Seller {
        Seller(
            id: userId,
            userId: userId,
            businessName: profile.businessName ?? profile.name ?? "Sem nome",
            description: profile.description,
            isOnline: configs.isOnline,
            currentLocation: configs.currentLocation,
            schedules: profile.schedules,
            menuId: profile.menuId,
            menuIds: profile.menuIds,
            rating: profile.rating,
            totalReviews: profile.totalReviews,
            isAvailableNow: configs.isOnline && (configs.isAvailableNow ?? configs.isOnline),
            profileImageURL: profile.profileImageURL
        )
    }

    static func profilePath(userId: String) -> String {
        "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)/\(Constants.FirebasePaths.sellerProfile)"
    }

    static func configsPath(userId: String) -> String {
        "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)/\(Constants.FirebasePaths.sellerConfigs)"
    }
}

private enum SellerRepositoryError: Error {
    case unavailable
}

struct SellerProfileRecord: Codable {
    var name: String?
    var businessName: String?
    var description: String?
    var cpf_cnpj: String?
    var cnpj: String?
    var createdAt: Double?
    var email: String?
    var phone: String?
    var userType: String?
    var schedules: [Schedule]?
    var menuId: String?
    var menuIds: [String]?
    var rating: Double?
    var totalReviews: Int?
    var profileImageURL: String?
}

struct SellerConfigsRecord: Codable {
    var currentLocation: Location?
    var isAvailableNow: Bool?
    var isOnline: Bool = false
}
