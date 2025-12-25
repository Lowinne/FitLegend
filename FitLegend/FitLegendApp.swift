//
//  FitLegendApp.swift
//  FitLegend
//
//  Created by Boris Prince on 24/12/2025.
//

import SwiftUI
import SwiftData
import FirebaseCore

@main
struct FitLegendApp: App {
    
    @StateObject var authManager = AuthManager()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    // C'est ici qu'on initialise la base de données pour nos 3 modèles
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            User.self,
            Exercise.self,
            WorkoutTemplate.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Impossible de créer le ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
            WindowGroup {
                Group {
                    if authManager.userSession != nil {
                        ContentView() // L'app normale
                    } else {
                        LoginView() // L'écran de connexion
                    }
                }
                .modelContainer(sharedModelContainer)
            }
        }
}

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()
    return true
  }
}
