//
//  CameraPermissionService.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/07/26.
//

import Foundation
import AVFoundation

enum CameraPermissionStatus {
    case authorized
    case denied
    case notDetermined
}

protocol CameraPermissionServiceProtocol {
    var currentStatus: CameraPermissionStatus { get }
    func requestPermission(completion: @escaping (Bool) -> Void)
}

class CameraPermissionService: CameraPermissionServiceProtocol {
    static let shared = CameraPermissionService()
    
    private init() {
        
    }
    
    var currentStatus: CameraPermissionStatus {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return .authorized
        case .denied, .restricted:
            return .denied
        case .notDetermined:
            return .notDetermined
        @unknown default:
            return .denied
        }
    }
    
    func requestPermission(completion: @escaping (Bool) -> Void) {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }
}
