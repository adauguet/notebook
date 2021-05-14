//
//  TutorielView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 23/03/2021.
//

import SwiftUI

struct TutorielView: View {
    var body: some View {
        if #available(iOS 14.0, *) {
            VStack {
                TabView {
                    VStack {
                        VStack(spacing: -10) {
                            HStack {
                                Text("tutorial_view.1.go_to")
                                Text("tutorial_view.1.settings").fontWeight(.bold)
                            }
                            Image("1.Settings")
                                .resizable()
                                .frame(width: 100, height: 100, alignment: .center)
                                .padding()
                                .shadow(radius: 10)
                        }
                        VStack(spacing: 0) {
                            HStack {
                                Text("tutorial_view.2.select")
                                Text("tutorial_view.2.contacts").fontWeight(.bold)
                            }
                            Image("2.TapContacts")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .padding()
                                .shadow(radius: 10)
                        }
                    }
                    VStack {
                        HStack {
                            Text("tutorial_view.3.select")
                            Text("tutorial_view.3.accounts").fontWeight(.bold)
                        }
                        Image("3.TapAccounts")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .padding()
                            .shadow(radius: 10)
                        HStack {
                            Text("tutorial_view.4.then_tap")
                            Text("tutorial_view.4.add_account").fontWeight(.bold)
                        }
                        Image("4.TapAddAccount")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .padding()
                            .shadow(radius: 10)
                    }
                    VStack {
                        HStack {
                            Text("tutorial_view.5.tap")
                            Text("tutorial_view.5.other").fontWeight(.bold)
                        }
                        Image("5.TapOther")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .padding()
                            .shadow(radius: 10)
                    }
                    VStack {
                        HStack {
                            Text("tutorial_view.6.tap")
                            Text("tutorial_view.6.add_carddav_account").fontWeight(.bold)
                        }
                        Image("6.TapAddCardDAVAccount")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .padding()
                            .shadow(radius: 10)
                    }
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("tutorial_view.7.fill_the_details")
                            Image("7.TapNext")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .shadow(radius: 10)
                            Text("tutorial_view.7.use_username_password")
                            HStack {
                                Text("tutorial_view.7.then_tap")
                                Text("tutorial_view.7.next").fontWeight(.bold)
                            }
                        }
                        .padding()
                    }
                    VStack(spacing: 16) {
                        Text("tutorial_view.8.congratulations")
                            .font(.title2)
                        Text("tutorial_view.8.contacts_now_synced")
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                        Image("8.Groups")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .shadow(radius: 10)
                        Text("tutorial_view.8.hide_show")
                        Image("9.Group")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .shadow(radius: 10)
                    }.padding()
                }.tabViewStyle(PageTabViewStyle(indexDisplayMode: PageTabViewStyle.IndexDisplayMode.always))
                    .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
            }
            .navigationBarTitle("", displayMode: .inline)
        } else {
            PageView(pages: makePages())
                .navigationBarTitle("", displayMode: .inline)
        }
    }

    func makePages() -> [AnyView] {
        return [
            AnyView(VStack {
                VStack(spacing: -10) {
                    HStack {
                        Text("tutorial_view.1.go_to")
                        Text("tutorial_view.1.settings").fontWeight(.bold)
                    }
                    Image("1.Settings")
                        .resizable()
                        .frame(width: 100, height: 100, alignment: .center)
                        .padding()
                        .shadow(radius: 10)
                }
                VStack(spacing: 0) {
                    HStack {
                        Text("tutorial_view.2.select")
                        Text("tutorial_view.2.contacts").fontWeight(.bold)
                    }
                    Image("2.TapContacts")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .padding()
                        .shadow(radius: 10)
                }
            }),
            AnyView(VStack {
                HStack {
                    Text("tutorial_view.3.select")
                    Text("tutorial_view.3.accounts").fontWeight(.bold)
                }
                Image("3.TapAccounts")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding()
                    .shadow(radius: 10)
                HStack {
                    Text("tutorial_view.4.then_tap")
                    Text("tutorial_view.4.add_account").fontWeight(.bold)
                }
                Image("4.TapAddAccount")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding()
                    .shadow(radius: 10)
            }),
            AnyView(VStack {
                HStack {
                    Text("tutorial_view.5.tap")
                    Text("tutorial_view.5.other").fontWeight(.bold)
                }
                Image("5.TapOther")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding()
                    .shadow(radius: 10)
            }),
            AnyView(VStack {
                HStack {
                    Text("tutorial_view.6.tap")
                    Text("tutorial_view.6.add_carddav_account").fontWeight(.bold)
                }
                Image("6.TapAddCardDAVAccount")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding()
                    .shadow(radius: 10)
            }),
            AnyView(ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("tutorial_view.7.fill_the_details")
                    Image("7.TapNext")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .shadow(radius: 10)
                    Text("tutorial_view.7.use_username_password")
                    HStack {
                        Text("tutorial_view.7.then_tap")
                        Text("tutorial_view.7.next").fontWeight(.bold)
                    }
                }
                .padding()
            }),
            AnyView(VStack(spacing: 16) {
                Text("tutorial_view.8.congratulations")
                    .font(.title)
                Text("tutorial_view.8.contacts_now_synced")
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                Image("8.Groups")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .shadow(radius: 10)
                Text("tutorial_view.8.hide_show")
                Image("9.Group")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .shadow(radius: 10)
            }.padding())
        ]
    }
}

struct TutorielView_Previews: PreviewProvider {
    static var previews: some View {
        TutorielView()
    }
}
