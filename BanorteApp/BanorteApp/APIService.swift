//
//  APIService.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 26/10/25.
//

import Foundation

class APIService {
    static let shared = APIService()

    private let baseURL = "https://api-banorte.onrender.com"

    private init() {}

    func login(email: String, password: String) async throws -> LoginResponse {
        let url = URL(string: "\(baseURL)/login")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = ["email": email, "password": password]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        if httpResponse.statusCode == 401 {
            throw APIError.invalidCredentials
        }

        guard httpResponse.statusCode == 200 else {
            throw APIError.serverError(httpResponse.statusCode)
        }

        let loginResponse = try JSONDecoder().decode(LoginResponse.self, from: data)
        return loginResponse
    }

    func createReceipt(receipt: ReceiptCreateRequest) async throws -> CreateReceiptResponse {
        let url = URL(string: "\(baseURL)/historial/new")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        request.httpBody = try JSONEncoder().encode(receipt)

        if let jsonData = request.httpBody, let jsonString = String(data: jsonData, encoding: .utf8) {
            print("DEBUG - Request Body JSON:")
            print(jsonString)
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            print("DEBUG - ERROR: No se pudo obtener HTTPResponse")
            throw APIError.invalidResponse
        }

        print("DEBUG - Status Code: \(httpResponse.statusCode)")

        guard httpResponse.statusCode == 201 else {
            if let errorData = String(data: data, encoding: .utf8) {
                print("DEBUG - Error Response: \(errorData)")
            }
            throw APIError.invalidResponse
        }

        let createResponse = try JSONDecoder().decode(CreateReceiptResponse.self, from: data)
        return createResponse
    }

    func updateReceipt(consumoId: Int, usuarioId: Int, receipt: ReceiptUpdateRequest) async throws {
        let url = URL(string: "\(baseURL)/historial/update/\(consumoId)/\(usuarioId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        request.httpBody = try JSONEncoder().encode(receipt)

        let (_, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }
    }

    func getReceipts(userId: Int) async throws -> [ReceiptResponse] {
        let url = URL(string: "\(baseURL)/historial/get/\(userId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }

        let receipts = try JSONDecoder().decode([ReceiptResponse].self, from: data)
        return receipts
    }

    func getServices() async throws -> [ServiceResponse] {
        let url = URL(string: "\(baseURL)/servicios/get")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }

        let services = try JSONDecoder().decode([ServiceResponse].self, from: data)
        return services
    }

    func getUserAccount(userId: Int) async throws -> UserAccountResponse {
        let url = URL(string: "\(baseURL)/usuarios/\(userId)/cuenta")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }

        let accountData = try JSONDecoder().decode(UserAccountResponse.self, from: data)
        return accountData
    }

    func cobrarUsuario(usuarioId: Int, amount: Int) async throws -> CobroResponse {
        let url = URL(string: "\(baseURL)/usuarios/\(usuarioId)/cobrar/\(amount)")!
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        if httpResponse.statusCode == 400 {
            throw APIError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }

        let cobroResponse = try JSONDecoder().decode(CobroResponse.self, from: data)
        return cobroResponse
    }

    func getAllUsers() async throws -> [UserListResponse] {
        let url = URL(string: "\(baseURL)/users")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }

        let users = try JSONDecoder().decode([UserListResponse].self, from: data)
        return users
    }
}

enum APIError: Error, LocalizedError {
    case invalidResponse
    case invalidCredentials
    case serverError(Int)
    case decodingError

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Respuesta inválida del servidor"
        case .invalidCredentials:
            return "Credenciales inválidas"
        case .serverError(let code):
            return "Error del servidor: \(code)"
        case .decodingError:
            return "Error al procesar datos"
        }
    }
}

struct LoginResponse: Codable {
    let success: Bool
    let user: UserData
    let message: String
}

struct UserData: Codable {
    let id_usuario: Int
    let nombre: String
    let email: String
    let ciudad_residencia: String
    let saldo_cuenta: Double?
    let num_cuenta: Int?
    let roles: Int?
}

struct ReceiptCreateRequest: Codable {
    let fecha_inicio: String
    let fecha_fin: String
    let monto_recibo: Double
    let cantidad_consumo: Double
    let unidad_consumo: String
    let proveedor: String
    let usuario_id: Int
    let numero_servicio: String
    let status: Int
}

struct CreateReceiptResponse: Codable {
    let success: Bool
    let consumo_id: Int
}

struct ReceiptUpdateRequest: Codable {
    let fecha_inicio: String
    let fecha_fin: String
    let monto_recibo: Double
    let cantidad_consumo: Double
    let unidad_consumo: String
    let proveedor: String
    let numero_servicio: String
    let status: Int
}

struct ReceiptResponse: Codable {
    let consumo_id: Int
    let fecha_inicio: String
    let fecha_fin: String
    let monto_recibo: Double
    let cantidad_consumo: Double
    let unidad_consumo: String
    let proveedor: String
    let numero_servicio: String
    let status: Int
}

struct ServiceResponse: Codable {
    let servicio_id: Int
    let tipo_servicio: String
    let proveedor_servicio: String
    let unidad_consumo: String
}

struct UserAccountResponse: Codable {
    let success: Bool
    let data: UserAccountData
}

struct UserAccountData: Codable {
    let nombre: String
    let email: String
    let ciudad_residencia: String
    let saldo_cuenta: Double?
    let num_cuenta: Int?
}

struct CobroResponse: Codable {
    let success: Bool
    let message: String
    let nuevo_saldo: Double
}

struct UserListResponse: Codable, Identifiable {
    let id_usuario: Int
    let nombre: String
    let email: String
    let ciudad_residencia: String

    var id: Int { id_usuario }
}

