import Foundation
import SwiftUI

struct UserAccount: Codable, Identifiable, Equatable {
    var id: String { email }
    var email: String
    var password: String
    var name: String
    var bio: String
    var accentTheme: String
    var profileImageData: Data?
}

enum AccountManager {
    private static let accountsKey = "savedUserAccounts"

    static func loadAccounts() -> [UserAccount] {
        guard let data = UserDefaults.standard.data(forKey: accountsKey),
              let accounts = try? JSONDecoder().decode([UserAccount].self, from: data) else {
            return []
        }
        return accounts
    }

    static func saveAccounts(_ accounts: [UserAccount]) {
        if let data = try? JSONEncoder().encode(accounts) {
            UserDefaults.standard.set(data, forKey: accountsKey)
        }
    }

    static func register(name: String, email: String, password: String) -> Result<UserAccount, AuthError> {
        var accounts = loadAccounts()
        if accounts.contains(where: { $0.email == email }) {
            return .failure(.emailAlreadyExists)
        }

        let newAccount = UserAccount(
            email: email,
            password: password,
            name: name,
            bio: "Amante del cine y las buenas historias.",
            accentTheme: AppTheme.morado.rawValue,
            profileImageData: nil
        )
        accounts.append(newAccount)
        saveAccounts(accounts)
        activateSession(for: newAccount)
        return .success(newAccount)
    }

    static func login(email: String, password: String) -> Result<UserAccount, AuthError> {
        let accounts = loadAccounts()
        guard let account = accounts.first(where: { $0.email == email }) else {
            return .failure(.accountNotFound)
        }
        guard account.password == password else {
            return .failure(.wrongPassword)
        }
        activateSession(for: account)
        return .success(account)
    }

    static func loginAsGuest() {
        var accounts = loadAccounts()
        let guestEmail = "invitado@local"
        if let existingGuest = accounts.first(where: { $0.email == guestEmail }) {
            activateSession(for: existingGuest)
        } else {
            let guest = UserAccount(
                email: guestEmail,
                password: "",
                name: "Invitado",
                bio: "Explorando películas en modo invitado.",
                accentTheme: AppTheme.morado.rawValue,
                profileImageData: nil
            )
            accounts.append(guest)
            saveAccounts(accounts)
            activateSession(for: guest)
        }
    }

    static func activateSession(for account: UserAccount) {
        let defaults = UserDefaults.standard
        defaults.set(account.email, forKey: "currentUserEmail")
        defaults.set(account.name, forKey: "userName")
        defaults.set(account.bio, forKey: "userBio")
        defaults.set(account.accentTheme, forKey: "accentTheme")
        defaults.set(account.profileImageData, forKey: "profileImageData")
        defaults.set(true, forKey: "isLoggedIn")
    }

    static func syncCurrentProfileChanges() {
        let defaults = UserDefaults.standard
        guard let currentEmail = defaults.string(forKey: "currentUserEmail"),
              !currentEmail.isEmpty else { return }

        var accounts = loadAccounts()
        guard let index = accounts.firstIndex(where: { $0.email == currentEmail }) else { return }

        accounts[index].name = defaults.string(forKey: "userName") ?? accounts[index].name
        accounts[index].bio = defaults.string(forKey: "userBio") ?? accounts[index].bio
        accounts[index].accentTheme = defaults.string(forKey: "accentTheme") ?? accounts[index].accentTheme
        accounts[index].profileImageData = defaults.data(forKey: "profileImageData")
        saveAccounts(accounts)
    }

    static func logout() {
        syncCurrentProfileChanges()
        let defaults = UserDefaults.standard
        defaults.set("", forKey: "currentUserEmail")
        defaults.set(false, forKey: "isLoggedIn")
    }

    enum AuthError: LocalizedError {
        case emailAlreadyExists
        case accountNotFound
        case wrongPassword

        var errorDescription: String? {
            switch self {
            case .emailAlreadyExists:
                return "Ya existe un perfil registrado con ese correo."
            case .accountNotFound:
                return "No existe una cuenta con ese correo. Crea una primero."
            case .wrongPassword:
                return "Contraseña incorrecta."
            }
        }
    }
}
