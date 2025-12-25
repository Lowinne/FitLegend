//
//  AuthManager.swift
//  FitLegend
//
//  Created by Boris Prince on 25/12/2025.
//


import Foundation
import FirebaseAuth
internal import Combine

class AuthManager: ObservableObject { 
    @Published var userSession: FirebaseAuth.User?
    
    init() {
        // On écoute les changements d'état de Firebase
        Auth.auth().addStateDidChangeListener { [weak self] _, user in
            // On s'assure que la mise à jour se fait sur le fil principal (UI)
            DispatchQueue.main.async {
                self?.userSession = user
            }
        }
    }
}
