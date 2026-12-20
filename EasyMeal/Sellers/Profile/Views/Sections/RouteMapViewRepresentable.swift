//
//  RouteMapViewRepresentable.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 03/07/26.
//MARK: TODO MATT  VERIFY COLORS
import SwiftUI
import MapKit
import Combine

struct RouteMapViewRepresentable: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    let annotations: [MapAnnotationItem]
    let route: MKRoute?
    let transportMode: RouteTransportMode
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.showsUserLocation = false
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        context.coordinator.transportMode = transportMode
        mapView.setRegion(region, animated: true)
        mapView.removeAnnotations(mapView.annotations.filter { !($0 is MKUserLocation) })
        mapView.removeOverlays(mapView.overlays)
        
        for annotation in annotations {
            let point = MKPointAnnotation()
            point.coordinate = annotation.coordinate
            point.title = annotation.title
            mapView.addAnnotation(point)
        }
        
        if let route = route {
            mapView.addOverlay(route.polyline)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(transportMode: transportMode)
    }
    
    class Coordinator: NSObject, MKMapViewDelegate {
        var transportMode: RouteTransportMode

        init(transportMode: RouteTransportMode) {
            self.transportMode = transportMode
            super.init()
        }
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard !(annotation is MKUserLocation) else { return nil }
            
            let identifier = "Pin"
            var pin = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKMarkerAnnotationView
            
            if pin == nil {
                pin = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
                pin?.canShowCallout = true
            } else {
                pin?.annotation = annotation
            }
            
            if annotation.title == "Você" {
                pin?.markerTintColor = .systemBlue
                pin?.glyphImage = UIImage(systemName: AppIcons.TabBar.profile)
            } else {
                pin?.markerTintColor = .systemOrange
                pin?.glyphImage = UIImage(systemName: AppIcons.Food.forkKnife)
            }
            
            return pin
        }
        
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = transportMode == .walking ? .systemGreen : .systemBlue
                renderer.lineWidth = transportMode == .walking ? 4 : 5
                renderer.lineCap = .round
                renderer.lineJoin = .round
                renderer.lineDashPattern = transportMode == .walking
                    ? [NSNumber(value: 10), NSNumber(value: 8)]
                    : nil
                renderer.alpha = 0.85
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}
