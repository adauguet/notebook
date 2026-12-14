//
//  URL+.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 03/06/2021.
//

import Foundation
import CoreLocation

extension URL {
    init(appleMapsCoordinate coordinate: CLLocationCoordinate2D) {
        self.init(string: "http://maps.apple.com/?daddr=\(coordinate.latitude),\(coordinate.longitude)")!
    }
    
    init(googleMapsCoordinate coordinate: CLLocationCoordinate2D) {
        self.init(string: "comgooglemaps://?daddr=\(coordinate.latitude),\(coordinate.longitude)&directionsmode=driving")!
    }
    
    init(wazeCoordinate coordinate: CLLocationCoordinate2D) {
        self.init(string: "waze://?ll=\(coordinate.latitude),\(coordinate.longitude)&navigate=yes")!
    }
}
