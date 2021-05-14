//
//  Onboarding.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 12/05/2021.
//

import SwiftUI

struct Onboarding: View {
    @EnvironmentObject var model: Model

    let user: CurrentUser
    
    enum Step {
        case welcome
        case name
        case emails
        case phoneNumbers
    }
    
    @State private var step = Step.welcome
    
    var body: some View {
        switch step {
        case .welcome:
            Welcome {
                step = .name
            }
        case .name:
            ConfirmName(viewModel: ConfirmName.ViewModel(user: user) {
                step = .emails
            })
        case .emails:
            ConfirmEmails(viewModel: ConfirmEmails.ViewModel(onClickBack: {
                step = .name
            }, onComplete: {
                step = .phoneNumbers
            }))
        case .phoneNumbers:
            ConfirmPhoneNumbers(phoneNumber: "06 00 00 00 03", onClickBack: {
                step = .emails
            }, onClickFinish: {
                model.state = .loggedIn
            })
        }
    }
}

struct Onboarding_Previews: PreviewProvider {
    static var previews: some View {
        Onboarding(user: CurrentUser(id: 0, hasCompletedOnboarding: false, prefix: "", givenName: "Antoine", middleName: "", familyName: "DAUGUET", previousFamilyName: "", suffix: "", avatarURL: nil))
    }
}
