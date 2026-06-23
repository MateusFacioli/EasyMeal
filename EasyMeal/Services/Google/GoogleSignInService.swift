//
//  GoogleSignInService.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 22/06/26.
//

import Foundation
import FirebaseAuth
import FirebaseCore
import GoogleSignIn
import Combine

protocol GoogleSignInServiceProtocol {
    func signInWithGoogle(presenting: UIViewController) -> AnyPublisher<UserModel, Error>
}

class GoogleSignInService: GoogleSignInServiceProtocol {
    private let databaseService: DatabaseServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.databaseService = databaseService
    }
    
    func signInWithGoogle(presenting: UIViewController) -> AnyPublisher<UserModel, Error> {
        Future<UserModel, Error> { [weak self] promise in
            guard let self = self else { return }
            
            guard let clientID = FirebaseApp.app()?.options.clientID else {
                promise(.failure(NSError(
                    domain: "GoogleSignIn",
                    code: -1,
                    userInfo: [NSLocalizedDescriptionKey: "Firebase Client ID não encontrado"]
                )))
                return
            }
            
            let config = GIDConfiguration(clientID: clientID)
            GIDSignIn.sharedInstance.configuration = config
            
            GIDSignIn.sharedInstance.signIn(withPresenting: presenting) { result, error in
                if let error = error {
                    promise(.failure(error))
                    return
                }
                
                guard let user = result?.user,
                      let idToken = user.idToken?.tokenString else {
                    promise(.failure(NSError(
                        domain: "GoogleSignIn",
                        code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Dados do Google inválidos"]
                    )))
                    return
                }
                
                let credential = GoogleAuthProvider.credential(
                    withIDToken: idToken,
                    accessToken: user.accessToken.tokenString
                )
                
                Auth.auth().signIn(with: credential) { authResult, error in
                    if let error = error {
                        promise(.failure(error))
                        return
                    }
                    
                    guard let firebaseUser = authResult?.user else {
                        promise(.failure(NSError(
                            domain: "GoogleSignIn",
                            code: -1,
                            userInfo: [NSLocalizedDescriptionKey: "Falha na autenticação Firebase"]
                        )))
                        return
                    }
                    
                    // Verificar/criar usuário
                    self.checkAndCreateUser(firebaseUser: firebaseUser)
                        .sink(
                            receiveCompletion: { completion in
                                if case .failure(let error) = completion {
                                    promise(.failure(error))
                                }
                            },
                            receiveValue: { userModel in
                                promise(.success(userModel))
                            }
                        )
                        .store(in: &self.cancellables)
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    private func checkAndCreateUser(firebaseUser: User) -> AnyPublisher<UserModel, Error> {
        let userId = firebaseUser.uid
        
        // Tentar buyer primeiro
        return databaseService.fetch(path: "\(Constants.FirebasePaths.users)/buyers/\(userId)")
            .catch { _ -> AnyPublisher<UserModel, Error> in
                // Tentar seller
                return self.databaseService.fetch(path: "\(Constants.FirebasePaths.users)/sellers/\(userId)")
            }
            .catch { _ -> AnyPublisher<UserModel, Error> in
                // Usuário novo - criar como buyer
                let newUser = UserModel(
                    id: userId,
                    email: firebaseUser.email ?? "",
                    name: firebaseUser.displayName ?? "Usuário Google",
                    cpf_cnpj: "",
                    phone: firebaseUser.phoneNumber ?? "",
                    address: nil,
                    userType: .buyer,
                    isPhoneVerified: false,
                    profileImageURL: firebaseUser.photoURL?.absoluteString,
                    createdAt: Date(),
                    fcmToken: nil
                )
                
                let userPath = "\(Constants.FirebasePaths.users)/buyers/\(userId)"
                
                return self.databaseService.save(newUser, path: userPath)
                    .map { _ in newUser }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
}
