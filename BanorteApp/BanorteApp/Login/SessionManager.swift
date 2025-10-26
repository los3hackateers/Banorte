//
//  SessionManager.swift
//  BanorteApp
//
//  Created by Angel Orlando Anguiano Peña on 25/10/25.
//

import SwiftUI
import Combine

class SessionManager: ObservableObject {
    @Published var isLoggedIn = false
    @Published var currentUser: User?
    
    init() {
        // Check if user is already logged in (for app restart)
        checkStoredLogin()
    }
    
    func login(email: String, password: String) {
        // TODO: Replace this with actual backend authentication
        // TODO: Make API call to validate credentials against database
        // TODO: Handle authentication response and errors
        
        // Frontend-only placeholder for development
        // Simple validation for testing
        if !email.isEmpty && !password.isEmpty {
            let user = User(email: email, name: email.components(separatedBy: "@").first ?? "User")
            self.currentUser = user
            self.isLoggedIn = true
            
            // Store login state
            UserDefaults.standard.set(true, forKey: "isLoggedIn")
            UserDefaults.standard.set(email, forKey: "userEmail")
            
            print("✅ Login successful for: \(email)")
        }
    }
    
    func logout() {
        self.isLoggedIn = false
        self.currentUser = nil
        
        // Clear stored login state
        UserDefaults.standard.removeObject(forKey: "isLoggedIn")
        UserDefaults.standard.removeObject(forKey: "userEmail")
        
        print("🚪 User logged out")
    }
    
    private func checkStoredLogin() {
        let isLoggedIn = UserDefaults.standard.bool(forKey: "isLoggedIn")
        let email = UserDefaults.standard.string(forKey: "userEmail")
        
        if isLoggedIn, let email = email {
            self.isLoggedIn = true
            self.currentUser = User(email: email, name: email.components(separatedBy: "@").first ?? "User")
            print("Restored login for: \(email)")
        }
    }
}

struct User {
    let email: String
    let name: String
}
