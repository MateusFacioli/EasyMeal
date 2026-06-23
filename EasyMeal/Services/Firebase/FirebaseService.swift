//
//  FirebaseService.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseDatabase
import FirebaseStorage

protocol FirebaseServiceProtocol {
    var auth: Auth { get }
    var database: Database { get }
    var storage: Storage { get }
    var currentUser: User? { get }
    func configure()
}

class FirebaseService: FirebaseServiceProtocol {
    static let shared = FirebaseService()
    
    let auth: Auth
    let database: Database
    let storage: Storage
    
    var currentUser: User? {
        return auth.currentUser
    }
    
    private init() {
        Database.database().isPersistenceEnabled = true
        self.auth = Auth.auth()
        self.database = Database.database()
        self.storage = Storage.storage()
        Storage.storage().maxOperationRetryTime = 120
    }
    
    func configure() {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
    }
}
