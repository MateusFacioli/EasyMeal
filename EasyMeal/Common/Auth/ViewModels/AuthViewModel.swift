//
//  AuthViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import Foundation
import FirebaseAuth
import Combine
import UIKit

class AuthViewModel: ObservableObject {
    @Published var currentUser: UserModel?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isAuthenticated = false
    @Published var loginError: String?
    
    private let authService: AuthServiceProtocol
    private let databaseService: DatabaseServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    private var authStateHandler: AuthStateDidChangeListenerHandle?
    private var isDeletingAccount = false
    private var hasTriedFetching = false
    private var isSigningIn = false
    
    init(authService: AuthServiceProtocol = AuthService(),
         databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.authService = authService
        self.databaseService = databaseService
        setupAuthStateListener()
    }
    
    private func setupAuthStateListener() {
        authStateHandler = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
           
            if self.isDeletingAccount {
                print("⏳ Aguardando exclusão da conta...")
                return
            }
            
            // Não processar durante signIn (evita race condition)
            if self.isSigningIn {
                print("⏳ SignIn em andamento, ignorando mudança de estado")
                return
            }
            
            DispatchQueue.main.async {
                if let user = user {
                    print("🔐 Auth state changed: Usuário autenticado - \(user.uid)")
                    self.isAuthenticated = true
                    
                    if self.currentUser == nil && !self.isLoading {
                        self.isLoading = true
                        self.fetchUserData(userId: user.uid)
                    }
                } else {
                    print("🔓 Auth state changed: Usuário deslogado")
                    if !self.isDeletingAccount {
                        self.clearState()
                    }
                }
            }
        }
    }
    
    private func fetchUserData(userId: String) {
        guard !hasTriedFetching else {
            print("⚠️ Já está buscando dados, ignorando chamada duplicada")
            return
        }
        
        hasTriedFetching = true
        print("📦 Buscando dados do usuário: \(userId)")
        
        guard Auth.auth().currentUser != nil else {
            print("⚠️ Usuário não está mais autenticado")
            self.clearState()
            self.hasTriedFetching = false
            return
        }
        
        let buyerPath = "\(Constants.FirebasePaths.users)/buyers/\(userId)"
        let sellerProfilePath = SellerRepository.profilePath(userId: userId)
        
        databaseService.fetch(path: buyerPath)
            .catch { error -> AnyPublisher<UserModel, Error> in
                print("⚠️ Não encontrado como buyer, tentando seller: \(error.localizedDescription)")
                return self.databaseService.fetch(path: sellerProfilePath)
                    .map { (profile: SellerProfileRecord) in
                        UserModel(
                            id: userId,
                            email: profile.email ?? "",
                            name: profile.name ?? profile.businessName ?? "Comerciante",
                            cpf_cnpj: profile.cpf_cnpj ?? profile.cnpj ?? "",
                            phone: profile.phone ?? "",
                            address: nil,
                            userType: .seller,
                            createdAt: profile.createdAt.map(Date.init(timeIntervalSince1970:)) ?? Date()
                        )
                    }
                    .catch { _ in
                        let legacySellerPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)"
                        let legacyProfilePath = "\(legacySellerPath)/sellerProfile"
                        
                        return self.databaseService.fetch(path: legacySellerPath)
                            .catch { _ in self.databaseService.fetch(path: legacyProfilePath) }
                            .map { (seller: Seller) in
                                UserModel(
                                    id: userId,
                                    email: "",
                                    name: seller.businessName,
                                    cpf_cnpj: "",
                                    phone: "",
                                    address: nil,
                                    userType: .seller
                                )
                            }
                            .eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.hasTriedFetching = false
                self?.isLoading = false
                
                if case .failure(let error) = completion {
                    print("❌ Erro ao buscar usuário: \(error.localizedDescription)")
                    
                    if (error as NSError).domain == "DatabaseService" && (error as NSError).code == -1 {
                        print("🔄 Usuário não encontrado no banco, fazendo logout...")
                        self?.clearState()
                        try? Auth.auth().signOut()
                    }
                }
            } receiveValue: { [weak self] user in
                self?.hasTriedFetching = false
                self?.isLoading = false
                print("✅ Usuário carregado: \(user.name)")
                self?.currentUser = user
                self?.isAuthenticated = true
                self?.loginError = nil
            }
            .store(in: &cancellables)
    }
    
    func signIn(email: String, password: String) {
        isLoading = true
        errorMessage = nil
        loginError = nil
        hasTriedFetching = false
        isSigningIn = true
        
        authService.signIn(email: email, password: password)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSigningIn = false
                self?.isLoading = false
                
                if case .failure(let error) = completion {
                    let message = FirebaseErrorHandler.handle(error, context: "signIn")
                    self?.errorMessage = message
                    self?.loginError = message
                    self?.isAuthenticated = false
                    self?.currentUser = nil
                    print("❌ Erro no login: \(error.localizedDescription)")
                }
            } receiveValue: { [weak self] user in
                print("✅ Login bem sucedido: \(user.email)")
                self?.currentUser = user
                self?.isAuthenticated = true
                self?.isLoading = false
                self?.loginError = nil
                NotificationCenter.default.post(name: .didLogin, object: nil)
            }
            .store(in: &cancellables)
    }
    
    func signUp(user: UserModel, password: String, businessName: String? = nil) {
        isLoading = true
        errorMessage = nil
        hasTriedFetching = false
        isSigningIn = true
        
        print("📝 Iniciando cadastro: \(user.email)")
        
        authService.signUp(user: user, password: password, businessName: businessName)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSigningIn = false
                if case .failure(let error) = completion {
                    self?.isLoading = false
                    self?.errorMessage = FirebaseErrorHandler.handle(error, context: "signUp")
                    print("❌ Erro no cadastro: \(error.localizedDescription)")
                }
            } receiveValue: { [weak self] user in
                print("✅ Cadastro bem sucedido: \(user.email)")
                print("👤 Tipo: \(user.userType.rawValue)")
                
                self?.currentUser = user
                self?.isAuthenticated = true
                self?.isLoading = false
                
                NotificationCenter.default.post(name: .didLogin, object: nil)
                
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            }
            .store(in: &cancellables)
    }
    
    func signOut() {
        do {
            clearState()
            try authService.signOut()
            print("✅ Logout realizado com sucesso")
        } catch {
            errorMessage = FirebaseErrorHandler.handle(error, context: "signOut")
            print("❌ Erro no logout: \(error)")
        }
    }
    
    func deleteAccount() {
        isDeletingAccount = true
        isLoading = true
        errorMessage = nil
        clearState()
        hasTriedFetching = true
        
        authService.deleteAccount()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isDeletingAccount = false
                self?.isLoading = false
                self?.hasTriedFetching = false
                
                if case .failure(let error) = completion {
                    print("❌ Erro ao deletar conta: \(error.localizedDescription)")
                    
                    if (error as NSError).code == 17014 {
                        self?.errorMessage = "Por segurança, faça logout e login novamente antes de excluir a conta."
                    } else {
                        self?.errorMessage = FirebaseErrorHandler.handle(error, context: "deleteAccount")
                    }
                    
                    if let user = Auth.auth().currentUser {
                        self?.isAuthenticated = true
                        self?.hasTriedFetching = false
                        self?.fetchUserData(userId: user.uid)
                    }
                } else {
                    print("✅ Conta deletada com sucesso")
                    self?.clearState()
                    self?.isAuthenticated = false
                    self?.hasTriedFetching = false
                    NotificationCenter.default.post(name: .didDeleteAccount, object: nil)
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }
    
    func refreshCurrentUser() {
        guard let uid = Auth.auth().currentUser?.uid else {
            clearState()
            return
        }
        hasTriedFetching = false
        isLoading = true
        fetchUserData(userId: uid)
    }
    
    func clearState() {
        DispatchQueue.main.async {
            self.currentUser = nil
            self.isAuthenticated = false
            self.isLoading = false
            self.errorMessage = nil
            self.hasTriedFetching = false
            print("🧹 Estado limpo")
        }
    }
    
    func clearLoginError() {
        loginError = nil
        errorMessage = nil
    }
    
    deinit {
        if let handler = authStateHandler {
            Auth.auth().removeStateDidChangeListener(handler)
        }
    }
}
