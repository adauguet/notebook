//
//  Coordiante.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 03/06/2021.
//

import Foundation
import CoreLocation

struct Coordinate: Hashable {
    let latitude: Double
    let longitude: Double
    
    init(coordinate: CLLocationCoordinate2D) {
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
    }
    
    var data: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

extension Coordinate: Identifiable {
    var id: Int {
        return self.hashValue
    }
}
