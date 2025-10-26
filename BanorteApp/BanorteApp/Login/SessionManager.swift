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
    @Published var isLoading = false
    @Published var errorMessage: String?

    init() {
        checkStoredLogin()
    }

    func login(email: String, password: String) {
        Task {
            await performLogin(email: email, password: password)
        }
    }

    @MainActor
    private func performLogin(email: String, password: String) async {
        isLoading = true
        errorMessage = nil

        do {
            let response = try await APIService.shared.login(email: email, password: password)

            let user = User(
                userId: response.user.id_usuario,
                email: response.user.email,
                name: response.user.nombre,
                ciudadResidencia: response.user.ciudad_residencia,
                saldoCuenta: response.user.saldo_cuenta ?? 0.0,
                numCuenta: response.user.num_cuenta ?? 0,
                role: response.user.roles ?? 1
            )

            self.currentUser = user
            self.isLoggedIn = true

            UserDefaults.standard.set(true, forKey: "isLoggedIn")
            UserDefaults.standard.set(response.user.id_usuario, forKey: "userId")
            UserDefaults.standard.set(email, forKey: "userEmail")
            UserDefaults.standard.set(response.user.nombre, forKey: "userName")
            UserDefaults.standard.set(response.user.ciudad_residencia, forKey: "userCiudad")
            UserDefaults.standard.set(response.user.saldo_cuenta ?? 0.0, forKey: "userSaldo")
            UserDefaults.standard.set(response.user.num_cuenta ?? 0, forKey: "userNumCuenta")
            UserDefaults.standard.set(response.user.roles ?? 1, forKey: "userRole")

            print("Login successful for: \(email)")
        } catch APIError.invalidCredentials {
            errorMessage = "Credenciales inválidas"
        } catch {
            errorMessage = "Error al iniciar sesión: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func logout() {
        self.isLoggedIn = false
        self.currentUser = nil

        UserDefaults.standard.removeObject(forKey: "isLoggedIn")
        UserDefaults.standard.removeObject(forKey: "userId")
        UserDefaults.standard.removeObject(forKey: "userEmail")
        UserDefaults.standard.removeObject(forKey: "userName")
        UserDefaults.standard.removeObject(forKey: "userCiudad")
        UserDefaults.standard.removeObject(forKey: "userSaldo")
        UserDefaults.standard.removeObject(forKey: "userNumCuenta")
        UserDefaults.standard.removeObject(forKey: "userRole")

        print("User logged out")
    }

    func refreshUserAccount() {
        guard let userId = currentUser?.userId else { return }

        Task {
            await performRefreshAccount(userId: userId)
        }
    }

    @MainActor
    private func performRefreshAccount(userId: Int) async {
        do {
            let response = try await APIService.shared.getUserAccount(userId: userId)

            if var user = currentUser {
                user.saldoCuenta = response.data.saldo_cuenta ?? 0.0
                user.numCuenta = response.data.num_cuenta ?? 0
                self.currentUser = user

                UserDefaults.standard.set(response.data.saldo_cuenta ?? 0.0, forKey: "userSaldo")
                UserDefaults.standard.set(response.data.num_cuenta ?? 0, forKey: "userNumCuenta")
            }
        } catch {
            print("Error refreshing account: \(error.localizedDescription)")
        }
    }

    private func checkStoredLogin() {
        let isLoggedIn = UserDefaults.standard.bool(forKey: "isLoggedIn")
        let userId = UserDefaults.standard.integer(forKey: "userId")
        let email = UserDefaults.standard.string(forKey: "userEmail")
        let name = UserDefaults.standard.string(forKey: "userName")
        let ciudad = UserDefaults.standard.string(forKey: "userCiudad")
        let saldo = UserDefaults.standard.double(forKey: "userSaldo")
        let numCuenta = UserDefaults.standard.integer(forKey: "userNumCuenta")
        let role = UserDefaults.standard.integer(forKey: "userRole")

        if isLoggedIn, let email = email, let name = name, let ciudad = ciudad, userId > 0 {
            self.isLoggedIn = true
            self.currentUser = User(
                userId: userId,
                email: email,
                name: name,
                ciudadResidencia: ciudad,
                saldoCuenta: saldo,
                numCuenta: numCuenta,
                role: role
            )
            print("Restored login for: \(email)")
        }
    }
}

struct User {
    let userId: Int
    let email: String
    let name: String
    let ciudadResidencia: String
    var saldoCuenta: Double
    var numCuenta: Int
    let role: Int

    var isAdmin: Bool {
        return role == 0
    }

    var formattedBalance: String {
        return String(format: "$%.2f", saldoCuenta)
    }

    var maskedAccountNumber: String {
        let numStr = String(numCuenta)
        if numStr.count >= 4 {
            let last4 = numStr.suffix(4)
            return "**** **** **** \(last4)"
        }
        return "**** **** **** \(numStr)"
    }
}
