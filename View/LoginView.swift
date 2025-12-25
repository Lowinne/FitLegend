//
//  LoginView.swift
//  FitLegend
//
//  Created by Boris Prince on 25/12/2025.
//


import SwiftUI
import FirebaseAuth

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var errorMsg = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Fond cohérent avec le reste de l'app
                LinearGradient(colors: [.black, .blue.opacity(0.3)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Image(systemName: "dumbbell.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(.blue)
                        .padding(.bottom, 20)
                    
                    Text("FitLegend")
                        .font(.largeTitle).bold()
                        .foregroundStyle(.white)
                    
                    VStack(spacing: 15) {
                        TextField("Email", text: $email)
                            .padding()
                            .background(.white.opacity(0.1))
                            .cornerRadius(10)
                            .foregroundStyle(.white)
                            .textInputAutocapitalization(.never)
                        
                        SecureField("Mot de passe", text: $password)
                            .padding()
                            .background(.white.opacity(0.1))
                            .cornerRadius(10)
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal)
                    
                    if !errorMsg.isEmpty {
                        Text(errorMsg)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                    
                    Button {
                        login()
                    } label: {
                        Text("Se connecter")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.blue)
                            .foregroundStyle(.white)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)
                    
                    Button("Créer un compte") {
                        register()
                    }
                    .foregroundStyle(.white.opacity(0.7))
                }
            }
        }
    }
    
    func login() {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                self.errorMsg = error.localizedDescription
            }
        }
    }
    
    func register() {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                self.errorMsg = error.localizedDescription
            }
        }
    }
}
