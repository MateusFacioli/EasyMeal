//
//  LocationSetupViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import SwiftUI
import Combine
import MapKit
import FirebaseAuth

class LocationSetupViewModel: ObservableObject {
    // São Paulo Sé 
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: -23.550614, longitude: -46.633050),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    @Published var selectedLocation: Location?
    @Published var isLoading = false
    @Published var showError = false
    @Published var errorMessage: String?
    @Published var searchQuery = ""
    @Published var searchResults: [MKLocalSearchCompletion] = []
    @Published var shouldDismiss = false
    
    var mapAnnotations: [MapAnnotationItem] {
        guard let location = selectedLocation else { return [] }
        return [MapAnnotationItem(coordinate: location.coordinate)]
    }
    
    private let locationService: LocationServiceProtocol
    private let databaseService: DatabaseServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    private let searchCompleter = MKLocalSearchCompleter()
    
    init(locationService: LocationServiceProtocol = LocationService(),
         databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.locationService = locationService
        self.databaseService = databaseService
        
        // ✅ Configurar search completer
        searchCompleter.resultTypes = .address
        searchCompleter.delegate = SearchCompleterDelegate.shared
        
        // Atualizar localização quando o centro do mapa mudar
        $region
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] region in
                self?.selectedLocation = Location(
                    latitude: region.center.latitude,
                    longitude: region.center.longitude
                )
            }
            .store(in: &cancellables)
        
        // Observar mudanças na busca
        $searchQuery
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] query in
                self?.searchCompleter.queryFragment = query
            }
            .store(in: &cancellables)

        // Observar resultados da busca
        NotificationCenter.default
            .publisher(for: .searchResultsUpdated)
            .compactMap { $0.object as? [MKLocalSearchCompletion] }
            .receive(on: RunLoop.main)
            .sink { [weak self] results in
                self?.searchResults = results
            }
            .store(in: &cancellables)
    }
    
    func checkLocationPermission() {
        locationService.requestPermission()
            .receive(on: RunLoop.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                    self?.showError = true
                }
            } receiveValue: { [weak self] status in
                if status == .authorizedWhenInUse || status == .authorizedAlways {
                    self?.useCurrentLocation()
                }
            }
            .store(in: &cancellables)
    }
    
    func useCurrentLocation() {
        isLoading = true
        
        locationService.getCurrentLocation()
            .receive(on: RunLoop.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                    self?.showError = true
                }
            } receiveValue: { [weak self] location in
                self?.selectedLocation = location
                self?.region.center = location.coordinate
                self?.isLoading = false
            }
            .store(in: &cancellables)
    }
    
    func saveLocation() {
        guard let location = selectedLocation,
              let userId = FirebaseService.shared.currentUser?.uid else {
            errorMessage = "Selecione uma localização primeiro"
            showError = true
            return
        }
        
        isLoading = true
        
        let locationData: [String: Any] = [
            "latitude": location.latitude,
            "longitude": location.longitude,
            "address": location.address ?? "",
            "placeName": location.placeName ?? ""
        ]
        
        let userPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)"
        let sellerProfilePath = "\(userPath)/sellerProfile"
        
        let userUpdate = databaseService.update(path: userPath, data: ["currentLocation": locationData])
        let sellerUpdate = databaseService.update(path: sellerProfilePath, data: ["currentLocation": locationData])
        
        Publishers.Zip(userUpdate, sellerUpdate)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                    self?.showError = true
                } else {
                    print("✅ Localização salva com sucesso!")
                    self?.shouldDismiss = true
                    NotificationCenter.default.post(name: NSNotification.Name("LocationSaved"), object: nil)
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }
    
    func searchLocation(_ completion: MKLocalSearchCompletion) {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "\(completion.title) \(completion.subtitle)"
        request.region = region
        
        MKLocalSearch(request: request).start { [weak self] response, error in
            guard let self = self,
                  let coordinate = response?.mapItems.first?.placemark.coordinate else { return }
            
            DispatchQueue.main.async {
                self.region.center = coordinate
                self.selectedLocation = Location(
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude,
                    address: completion.subtitle.isEmpty ? completion.title : completion.subtitle,
                    placeName: completion.title
                )
                self.searchQuery = ""
                self.searchResults = []
            }
        }
    }

    func clearSearch() {
        searchQuery = ""
        searchResults = []
    }
}
