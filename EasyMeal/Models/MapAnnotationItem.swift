//
//  MapAnnotationItem.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 01/07/26.
//

import MapKit

struct MapAnnotationItem: Identifiable {
    let id: String
    let title: String?
    let coordinate: CLLocationCoordinate2D
    var isBuyer: Bool = false
    var rating: Double = 0
    var isOnline: Bool = false
    
    // Inicializador para Seller (com todos os dados)
    init(id: String, title: String?, coordinate: CLLocationCoordinate2D, isBuyer: Bool = false, rating: Double = 0, isOnline: Bool = false) {
        self.id = id
        self.title = title
        self.coordinate = coordinate
        self.isBuyer = isBuyer
        self.rating = rating
        self.isOnline = isOnline
    }
    
    // Inicializador simples para LocationSetup (só coordenada)
    init(coordinate: CLLocationCoordinate2D) {
        self.id = UUID().uuidString
        self.title = nil
        self.coordinate = coordinate
    }
}
