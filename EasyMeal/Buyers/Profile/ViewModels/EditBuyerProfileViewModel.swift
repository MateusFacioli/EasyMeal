//
//  EditBuyerProfileViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import Foundation
import Combine
import FirebaseAuth
import UIKit

class EditBuyerProfileViewModel: ObservableObject {
    // Dados do usuário
    @Published var fullName = ""
    @Published var phone = ""
    @Published var address = ""
    @Published var email = ""
    
    // Preferências
    @Published var searchRadius: Double = 1000
    @Published var preferredPayment = "PIX"
    @Published var newSellersNotification = true
    @Published var offersNotification = true
    @Published var orderUpdatesNotification = true
    
    // Estado
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    
    // Erros de validação
    @Published var nameError: String?
    @Published var phoneError: String?
    @Published var emailError: String?
    
    private let databaseService: DatabaseServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    private var originalData: (name: String, phone: String, address: String, searchRadius: Double, payment: String, newSellers: Bool, offers: Bool, orderUpdates: Bool)?
    
    var hasChanges: Bool {
        guard let original = originalData else { return false }
        return fullName != original.name ||
               phone != original.phone ||
               address != original.address ||
               Int(searchRadius) != Int(original.searchRadius) ||
               preferredPayment != original.payment ||
               newSellersNotification != original.newSellers ||
               offersNotification != original.offers ||
               orderUpdatesNotification != original.orderUpdates
    }
    
    var isFormValid: Bool {
        return !fullName.isEmpty &&
               fullName.count >= 3 &&
               Validators.isValidPhone(phone) &&
               nameError == nil &&
               phoneError == nil
    }
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.databaseService = databaseService
    }
    
    // MARK: - Load Profile
    func loadProfile() {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Usuário não autenticado"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        // Carregar UserModel primeiro (dados básicos)
        let userPath = "\(Constants.FirebasePaths.users)/buyers/\(userId)"
        
        databaseService.fetch(path: userPath)
            .flatMap { [weak self] (userModel: UserModel) -> AnyPublisher<Buyer?, Error> in
                // Salvar dados do UserModel
                self?.fullName = userModel.name
                self?.phone = userModel.phone
                self?.address = userModel.address ?? ""
                self?.email = userModel.email
                
                // Tentar carregar Buyer profile
                let buyerProfilePath = "\(userPath)/buyerProfile"
                return self?.databaseService.fetch(path: buyerProfilePath)
                    .map { Optional($0) }
                    .catch { _ in Just<Buyer?>(nil).setFailureType(to: Error.self) }
                    .eraseToAnyPublisher() ?? Empty().eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    print("❌ Error loading profile for edit: \(error)")
                    self?.errorMessage = "Erro ao carregar perfil"
                }
            } receiveValue: { [weak self] buyer in
                print("✅ Perfil carregado para edição")
                
                // Carregar preferências do Buyer
                if let buyer = buyer {
                    self?.searchRadius = buyer.searchRadius ?? 1000
                    self?.newSellersNotification = buyer.notificationPreferences?.newOffersNearby ?? true
                    self?.offersNotification = buyer.notificationPreferences?.promotions ?? true
                    self?.orderUpdatesNotification = buyer.notificationPreferences?.orderUpdates ?? true
                }
                
                // Salvar dados originais para comparação
                self?.originalData = (
                    name: self?.fullName ?? "",
                    phone: self?.phone ?? "",
                    address: self?.address ?? "",
                    searchRadius: self?.searchRadius ?? 1000,
                    payment: self?.preferredPayment ?? "PIX",
                    newSellers: self?.newSellersNotification ?? true,
                    offers: self?.offersNotification ?? true,
                    orderUpdates: self?.orderUpdatesNotification ?? true
                )
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Validations
    func validateName() {
        if fullName.isEmpty {
            nameError = "Nome é obrigatório"
        } else if fullName.count < 3 {
            nameError = "Mínimo 3 caracteres"
        } else {
            nameError = nil
        }
    }
    
    func validatePhone() {
        if phone.isEmpty {
            phoneError = "Telefone é obrigatório"
        } else {
            let validation = Validators.validatePhone(phone)
            if !validation.isValid {
                phoneError = validation.error
            } else {
                phoneError = nil
            }
        }
    }
    
    func formatPhone() {
        phone = Validators.formatPhone(phone)
    }
    
    func validateAll() {
        validateName()
        validatePhone()
    }
    
    // MARK: - Save Changes
    func saveChanges(completion: @escaping () -> Void) {
        validateAll()
        
        guard isFormValid else {
            errorMessage = "Corrija os erros antes de salvar"
            return
        }
        
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Usuário não autenticado"
            return
        }
        
        isSaving = true
        errorMessage = nil
        successMessage = nil
        
        // 1. Atualizar UserModel (dados básicos)
        let userPath = "\(Constants.FirebasePaths.users)/buyers/\(userId)"
        let userData: [String: Any] = [
            "name": fullName,
            "phone": phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined(),
            "address": address
        ]
        
        // 2. Atualizar Buyer Profile (preferências)
        let notificationPreferences = NotificationPreferences(
            favoriteSellerOnline: true,
            newOffersNearby: newSellersNotification,
            orderUpdates: orderUpdatesNotification,
            promotions: offersNotification
        )
        
        let updatedBuyer = Buyer(
            id: userId,
            userId: userId,
            favoriteSellerIds: nil, // Manter favoritos existentes
            searchRadius: searchRadius,
            notificationPreferences: notificationPreferences,
            profileImageURL: nil // Manter imagem existente
        )
        
        let buyerProfilePath = "\(userPath)/buyerProfile"
        
        // Atualizar os dois em paralelo
        Publishers.Zip(
            databaseService.update(path: userPath, data: userData),
            databaseService.save(updatedBuyer, path: buyerProfilePath)
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completionResult in
            self?.isSaving = false
            if case .failure(let error) = completionResult {
                print("❌ Error saving changes: \(error)")
                self?.errorMessage = "Erro ao salvar: \(error.localizedDescription)"
            }
        } receiveValue: { [weak self] _ in
            print("✅ Perfil atualizado com sucesso!")
            self?.successMessage = "Perfil atualizado!"
            
            // Atualizar dados originais
            self?.originalData = (
                name: self?.fullName ?? "",
                phone: self?.phone ?? "",
                address: self?.address ?? "",
                searchRadius: self?.searchRadius ?? 1000,
                payment: self?.preferredPayment ?? "PIX",
                newSellers: self?.newSellersNotification ?? true,
                offers: self?.offersNotification ?? true,
                orderUpdates: self?.orderUpdatesNotification ?? true
            )
            
            // Feedback
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            
            // Fechar após 1 segundo
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                completion()
            }
        }
        .store(in: &cancellables)
    }
    
    // MARK: - Update Display Name no Firebase Auth
    func updateDisplayName() {
        guard let user = Auth.auth().currentUser else { return }
        
        let changeRequest = user.createProfileChangeRequest()
        changeRequest.displayName = fullName
        changeRequest.commitChanges { error in
            if let error = error {
                print("⚠️ Erro ao atualizar display name: \(error)")
            } else {
                print("✅ Display name atualizado no Auth")
            }
        }
    }
}
