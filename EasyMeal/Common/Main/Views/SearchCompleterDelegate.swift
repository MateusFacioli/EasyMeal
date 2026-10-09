//
//  SearchCompleterDelegate.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 03/07/26.
//

import MapKit
import Foundation

class SearchCompleterDelegate: NSObject, MKLocalSearchCompleterDelegate {
    static let shared = SearchCompleterDelegate()
    
    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        NotificationCenter.default.post(
            name: .searchResultsUpdated,
            object: completer.results
        )
    }
    
    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        print("❌ Search completer error: \(error.localizedDescription)")
    }
}
