//
//  NavigationActionSheet.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 03/06/2021.
//

import CoreLocation
import SwiftUI

func NavigateActionSheet(coordinate: CLLocationCoordinate2D) -> ActionSheet {

    var installedNavigationApps = [("Apple Maps", URL(appleMapsCoordinate: coordinate))]

    let googleURL = URL(googleMapsCoordinate: coordinate)
    if UIApplication.shared.canOpenURL(googleURL) {
        installedNavigationApps.append(("Google Maps", googleURL))
    }

    let wazeURL = URL(wazeCoordinate: coordinate)
    if UIApplication.shared.canOpenURL(wazeURL) {
        installedNavigationApps.append(("Waze", wazeURL))
    }

    var buttons: [ActionSheet.Button] = []
    for app in installedNavigationApps {
        let button: ActionSheet.Button = .default(Text(app.0)) {
            UIApplication.shared.open(app.1, options: [:], completionHandler: nil)
        }
        buttons.append(button)
    }
    buttons.append(.cancel())

    return ActionSheet(title: Text("contact_detail_view.navigation"), buttons: buttons)
}
