//
//  MenuSetupViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import Combine
import FirebaseAuth
import Foundation
import UIKit

final class MenuSetupViewModel: ObservableObject {
    @Published var menus: [MenuModel] = []
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var successMessage: String?
    @Published var showSuccess = false

    let defaultCategories = ["Lanches", "Pratos", "Bebidas", "Sobremesas", "Porções", "Outros"]

    private let menuRepository: MenuRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()

    init(menuRepository: MenuRepositoryProtocol = MenuRepository()) {
        self.menuRepository = menuRepository
    }

    var currentSellerId: String? {
        FirebaseService.shared.currentUser?.uid
    }

    func loadMenus() {
        guard let sellerId = currentSellerId else {
            presentError("Usuário não autenticado. Faça login novamente.")
            return
        }

        isLoading = true
        menuRepository.fetchMenus(for: sellerId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.presentError("Não foi possível carregar os cardápios: \(error.localizedDescription)")
                }
            } receiveValue: { [weak self] fetchedMenus in
                self?.menus = fetchedMenus
            }
            .store(in: &cancellables)
    }

    func makeNewMenuDraft() -> MenuModel {
        let count = menus.count + 1
        let defaultName = count == 1 ? "Cardápio Principal" : "Cardápio \(count)"
        return MenuModel(
            id: UUID().uuidString,
            sellerId: currentSellerId ?? "",
            name: defaultName,
            description: nil,
            items: [],
            categories: [],
            isActive: true,
            lastUpdated: Date()
        )
    }

    func saveMenu(
        _ draftMenu: MenuModel,
        pendingImagesByItemId: [String: [UIImage]],
        onSuccess: @escaping () -> Void
    ) {
        guard let sellerId = currentSellerId else {
            presentError("Usuário não autenticado. Faça login novamente.")
            return
        }

        let trimmedName = draftMenu.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            presentError("Informe um nome para o cardápio.")
            return
        }

        isSaving = true

        var menuToSave = draftMenu
        menuToSave.sellerId = sellerId
        menuToSave.name = trimmedName
        let trimmedDescription = draftMenu.description?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        menuToSave.description = trimmedDescription.isEmpty ? nil : trimmedDescription

        let itemsWithPendingImages = menuToSave.items.filter {
            !(pendingImagesByItemId[$0.id]?.isEmpty ?? true)
        }

        let uploadPublisher: AnyPublisher<([String: [String]], [String]), Never>
        if itemsWithPendingImages.isEmpty {
            uploadPublisher = Just(([:], [])).eraseToAnyPublisher()
        } else {
            let itemUploads = itemsWithPendingImages.map { item -> AnyPublisher<(String, [String], String?), Never> in
                let images = pendingImagesByItemId[item.id] ?? []
                return menuRepository.uploadItemImages(
                    images,
                    sellerId: sellerId,
                    menuId: menuToSave.id,
                    itemId: item.id
                )
                .map { urls in (item.id, urls, nil as String?) }
                .catch { error in
                    Just((item.id, [], error.localizedDescription))
                }
                .eraseToAnyPublisher()
            }

            uploadPublisher = Publishers.MergeMany(itemUploads)
                .collect()
                .map { results in
                    var urlsByItemId: [String: [String]] = [:]
                    var uploadErrors: [String] = []
                    for (itemId, urls, errorMessage) in results {
                        if !urls.isEmpty {
                            urlsByItemId[itemId] = urls
                        }
                        if let errorMessage, !uploadErrors.contains(errorMessage) {
                            uploadErrors.append(errorMessage)
                        }
                    }
                    return (urlsByItemId, uploadErrors)
                }
                .eraseToAnyPublisher()
        }

        uploadPublisher
            .setFailureType(to: Error.self)
            .flatMap { [weak self] (uploadedURLsByItemId, uploadErrors) -> AnyPublisher<(MenuModel, [String]), Error> in
                guard let self else {
                    return Fail(error: NSError(domain: "MenuSetup", code: -1)).eraseToAnyPublisher()
                }

                menuToSave.items = menuToSave.items.map { item in
                    var updatedItem = item
                    if let newURLs = uploadedURLsByItemId[item.id], !newURLs.isEmpty {
                        updatedItem.imageURLs.append(contentsOf: newURLs)
                    }
                    return updatedItem
                }
                menuToSave.categories = menuToSave.displayCategories
                menuToSave.lastUpdated = Date()

                return self.menuRepository.saveMenu(menuToSave, allMenus: self.menus)
                    .map { savedMenu in (savedMenu, uploadErrors) }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion {
                    self?.presentError("Erro ao salvar cardápio: \(error.localizedDescription)")
                }
            } receiveValue: { [weak self] savedMenu, uploadErrors in
                guard let self else { return }
                if let index = self.menus.firstIndex(where: { $0.id == savedMenu.id }) {
                    self.menus[index] = savedMenu
                } else {
                    self.menus.append(savedMenu)
                }
                self.sortMenusInPlace()
                NotificationCenter.default.post(name: .menuSaved, object: savedMenu.id)
                onSuccess()

                if uploadErrors.isEmpty {
                    self.successMessage = "Cardápio \"\(savedMenu.displayName)\" salvo com sucesso!"
                    self.showSuccess = true
                } else {
                    self.presentError("Cardápio \"\(savedMenu.displayName)\" salvo no banco de dados, mas as imagens não foram enviadas.\n\n\(uploadErrors.joined(separator: "\n"))")
                }
            }
            .store(in: &cancellables)
    }

    func toggleMenuActive(_ menu: MenuModel, isActive: Bool) {
        guard let index = menus.firstIndex(where: { $0.id == menu.id }) else { return }
        var updatedMenu = menu
        updatedMenu.isActive = isActive
        updatedMenu.lastUpdated = Date()
        menus[index] = updatedMenu
        sortMenusInPlace()

        menuRepository.saveMenu(updatedMenu, allMenus: menus)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    // Reverter estado em caso de erro
                    if let revertIndex = self?.menus.firstIndex(where: { $0.id == menu.id }) {
                        self?.menus[revertIndex] = menu
                        self?.sortMenusInPlace()
                    }
                    self?.presentError("Não foi possível atualizar o status do cardápio: \(error.localizedDescription)")
                }
            } receiveValue: { savedMenu in
                NotificationCenter.default.post(name: .menuSaved, object: savedMenu.id)
            }
            .store(in: &cancellables)
    }

    func deleteMenu(_ menu: MenuModel) {
        guard let sellerId = currentSellerId else { return }

        let previousMenus = menus
        let remaining = menus.filter { $0.id != menu.id }
        menus = remaining

        menuRepository.deleteMenu(sellerId: sellerId, menuId: menu.id, remainingMenus: remaining)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.menus = previousMenus
                    self?.presentError("Não foi possível excluir o cardápio: \(error.localizedDescription)")
                }
            } receiveValue: { _ in
                NotificationCenter.default.post(name: .menuSaved, object: nil)
            }
            .store(in: &cancellables)
    }

    private func sortMenusInPlace() {
        menus.sort {
            if $0.isActive != $1.isActive {
                return $0.isActive && !$1.isActive
            }
            return $0.lastUpdated > $1.lastUpdated
        }
    }

    private func presentError(_ message: String) {
        errorMessage = message
        showError = true
    }
}
