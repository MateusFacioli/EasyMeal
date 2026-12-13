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
    @Published var isLocating = false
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
                DispatchQueue.main.async {
                    self?.selectedLocation = Location(
                        latitude: region.center.latitude,
                        longitude: region.center.longitude
                    )
                }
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
                // A tela não busca GPS automaticamente.
                _ = status
            }
            .store(in: &cancellables)
    }
    
    func useCurrentLocation() {
        guard !isLocating, !isLoading,
              let userId = FirebaseService.shared.currentUser?.uid else { return }

        isLocating = true
        showError = false
        errorMessage = nil

        // Salva a posição selecionada e fecha imediatamente.
        let selected = selectedLocation ?? Location(
            latitude: region.center.latitude,
            longitude: region.center.longitude
        )
        persistLocation(selected, userId: userId)
        shouldDismiss = true

        // O GPS é opcional e nunca bloqueia o fechamento da tela.
        let databaseService = self.databaseService
        let locationService = self.locationService
        let configsPath = SellerRepository.configsPath(userId: userId)

        let gpsUpdate = locationService.getCurrentLocation()
            .flatMap { location -> AnyPublisher<Void, Error> in
                let locationData: [String: Any] = [
                    "currentLocation": [
                        "latitude": location.latitude,
                        "longitude": location.longitude,
                        "address": location.address ?? "",
                        "placeName": location.placeName ?? ""
                    ]
                ]
                return databaseService.update(path: configsPath, data: locationData)
            }
            .eraseToAnyPublisher()

        LocationSetupBackgroundTasks.shared.perform(gpsUpdate) { result in
            DispatchQueue.main.async {
                self.isLocating = false
            }

            switch result {
            case .success:
                print("📍 Localização real atualizada em segundo plano")
            case .failure(let error):
                print("⚠️ GPS indisponível; mantendo a localização escolhida: \(error.localizedDescription)")
            }
        }
    }

    private func persistLocation(_ location: Location, userId: String) {
        let locationData: [String: Any] = [
            "latitude": location.latitude,
            "longitude": location.longitude,
            "address": location.address ?? "",
            "placeName": location.placeName ?? ""
        ]

        let update = databaseService.update(
            path: SellerRepository.configsPath(userId: userId),
            data: ["currentLocation": locationData]
        )

        LocationSetupBackgroundTasks.shared.perform(update) { result in
            switch result {
            case .success:
                NotificationCenter.default.post(name: NSNotification.Name("LocationSaved"), object: nil)
            case .failure(let error):
                print("⚠️ Não foi possível salvar a localização escolhida: \(error.localizedDescription)")
            }
        }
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
        
        let configsPath = SellerRepository.configsPath(userId: userId)
        
        databaseService.update(path: configsPath, data: ["currentLocation": locationData])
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

private final class LocationSetupBackgroundTasks {
    static let shared = LocationSetupBackgroundTasks()

    private var tasks: [UUID: AnyCancellable] = [:]

    func perform(
        _ publisher: AnyPublisher<Void, Error>,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        let taskID = UUID()

        let cancellable = publisher
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] result in
                    if case .failure(let error) = result {
                        completion(.failure(error))
                    }
                    self?.tasks.removeValue(forKey: taskID)
                },
                receiveValue: {
                    completion(.success(()))
                }
            )

        tasks[taskID] = cancellable
    }
}
