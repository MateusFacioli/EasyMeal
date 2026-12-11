//
//  LocationService.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import Foundation
import CoreLocation
import Combine

protocol LocationServiceProtocol {
    func getCurrentLocation() -> AnyPublisher<Location, Error>
    func requestPermission() -> AnyPublisher<CLAuthorizationStatus, Error>
}

class LocationService: NSObject, LocationServiceProtocol, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    private var locationPromise: ((Result<Location, Error>) -> Void)?
    private var permissionPromise: ((Result<CLAuthorizationStatus, Error>) -> Void)?
    private var locationRetryCount = 0
    private let maximumLocationRetries = 3
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = kCLDistanceFilterNone
    }
    
    func getCurrentLocation() -> AnyPublisher<Location, Error> {
        Future<Location, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(NSError(domain: "LocationService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Service not available"])))
                return
            }
            
            guard CLLocationManager.locationServicesEnabled() else {
                promise(.failure(NSError(
                    domain: "LocationService",
                    code: -6,
                    userInfo: [NSLocalizedDescriptionKey: "Os Serviços de Localização estão desativados no sistema."]
                )))
                return
            }

            // Verificar permissão
            let status = self.locationManager.authorizationStatus
            
            switch status {
            case .notDetermined:
                self.locationRetryCount = 0
                self.locationPromise = { result in
                    switch result {
                    case .success(let location):
                        promise(.success(location))
                    case .failure(let error):
                        promise(.failure(error))
                    }
                }
                self.requestAuthorizationIfNeeded()
                
            case .restricted, .denied:
                promise(.failure(NSError(domain: "LocationService", code: -2, userInfo: [NSLocalizedDescriptionKey: "Location permission denied"])))
                
            case .authorizedWhenInUse, .authorizedAlways:
                self.locationRetryCount = 0
                self.locationPromise = { result in
                    switch result {
                    case .success(let location):
                        promise(.success(location))
                    case .failure(let error):
                        promise(.failure(error))
                    }
                }
                self.locationManager.requestLocation()
                
            @unknown default:
                promise(.failure(NSError(domain: "LocationService", code: -3, userInfo: [NSLocalizedDescriptionKey: "Unknown authorization status"])))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func requestPermission() -> AnyPublisher<CLAuthorizationStatus, Error> {
        Future<CLAuthorizationStatus, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(NSError(domain: "LocationService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Service not available"])))
                return
            }
            
            guard CLLocationManager.locationServicesEnabled() else {
                promise(.failure(NSError(
                    domain: "LocationService",
                    code: -6,
                    userInfo: [NSLocalizedDescriptionKey: "Os Serviços de Localização estão desativados no sistema."]
                )))
                return
            }

            let status = self.locationManager.authorizationStatus
            
            if status == .notDetermined {
                self.permissionPromise = { result in
                    switch result {
                    case .success(let updatedStatus):
                        promise(.success(updatedStatus))
                    case .failure(let error):
                        promise(.failure(error))
                    }
                }
                self.requestAuthorizationIfNeeded()
            } else {
                promise(.success(status))
            }
        }
        .eraseToAnyPublisher()
    }
    
    private func requestAuthorizationIfNeeded() {
        guard locationManager.authorizationStatus == .notDetermined else { return }
        
        DispatchQueue.main.async { [weak self] in
            self?.locationManager.requestWhenInUseAuthorization()
        }
    }
    
    // MARK: - CLLocationManagerDelegate
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        locationRetryCount = 0
        guard let location = locations.last else {
            locationPromise?(.failure(NSError(domain: "LocationService", code: -4, userInfo: [NSLocalizedDescriptionKey: "No location data"])))
            locationPromise = nil
            return
        }
        
        let customLocation = Location(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude
        )
        
        // As coordenadas são suficientes para atualizar o mapa e o Firebase.
        // O reverse geocoding podia ficar aguardando a rede por minutos e
        // mantinha os botões de localização/online em loading.
        locationPromise?(.success(customLocation))
        locationPromise = nil
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard let coreLocationError = error as? CLError,
              coreLocationError.code == .locationUnknown else {
            locationPromise?(.failure(error))
            locationPromise = nil
            return
        }

        guard locationPromise != nil else { return }

        if locationRetryCount < maximumLocationRetries {
            locationRetryCount += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                guard let self, self.locationPromise != nil else { return }
                self.locationManager.requestLocation()
            }
            return
        }

        locationPromise?(.failure(NSError(
            domain: "LocationService",
            code: -5,
            userInfo: [NSLocalizedDescriptionKey: "Não foi possível obter sua localização. Verifique se o serviço de localização está ativo e tente novamente."]
        )))
        locationPromise = nil
        locationRetryCount = 0
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            permissionPromise?(.success(status))
            permissionPromise = nil
            
            if locationPromise != nil {
                DispatchQueue.main.async { [weak self] in
                    self?.locationManager.requestLocation()
                }
            }
        } else if status == .denied || status == .restricted {
            let error = NSError(
                domain: "LocationService",
                code: -2,
                userInfo: [NSLocalizedDescriptionKey: "Permissão de localização negada. Ative-a em Ajustes > Privacidade e Segurança > Serviços de Localização."]
            )
            permissionPromise?(.failure(error))
            permissionPromise = nil
            locationPromise?(.failure(error))
            locationPromise = nil
        }
    }
}
