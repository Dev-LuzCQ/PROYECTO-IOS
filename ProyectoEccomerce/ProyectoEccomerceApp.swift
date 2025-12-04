//
//  ProyectoEccomerceApp.swift
//  ProyectoEccomerce
//
//  Created by Luz Clarita Cama Quea on 14/10/25.
//

import SwiftUI
import GoogleSignIn

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        return GIDSignIn.sharedInstance.handle(url)
    }
}

@main
struct ProyectoEccomerceApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
//            UsuariosView()
            AppCoordinatorView()
//            LoginView()
//            CreateAccountView()
            
            
        }
    }
}
