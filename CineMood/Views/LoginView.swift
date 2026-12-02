import SwiftUI
import UIKit

struct LoginView: View {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @AppStorage("accentTheme") private var accentTheme: String = AppTheme.morado.rawValue

    @State private var isRegisterMode: Bool = false
    @State private var nameInput: String = ""
    @State private var emailInput: String = ""
    @State private var passwordInput: String = ""
    @State private var showPassword: Bool = false
    @State private var errorMessage: String?
    @State private var savedAccounts: [UserAccount] = []

    @FocusState private var focusedField: Field?

    private enum Field {
        case name, email, password
    }

    private var themeColor: Color {
        AppTheme(rawValue: accentTheme)?.color ?? .indigo
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    themeColor.opacity(0.18),
                    Color(.systemGroupedBackground),
                    Color(.systemBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                if verticalSizeClass == .compact {
                    HStack(alignment: .top, spacing: 28) {
                        VStack(spacing: 16) {
                            brandingSection
                            savedProfilesSection
                        }
                        .frame(maxWidth: .infinity)

                        formCard
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                } else {
                    VStack(spacing: 20) {
                        brandingSection
                            .padding(.top, 16)
                        savedProfilesSection
                        formCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .onAppear {
            savedAccounts = AccountManager.loadAccounts().filter { $0.email != "invitado@local" }
            if savedAccounts.isEmpty {
                isRegisterMode = true
            }
        }
        .onChange(of: isRegisterMode) { _, _ in
            errorMessage = nil
        }
    }

    private var brandingSection: some View {
        VStack(spacing: 10) {
            if let uiImage = UIImage(named: "AppLogo") {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: themeColor.opacity(0.3), radius: 8, x: 0, y: 4)
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(
                            LinearGradient(
                                colors: [themeColor, .pink],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                    Image(systemName: "iphone.radiowaves.left.and.right")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(.white)
                }
            }

            Text("Shake & Watch")
                .font(.title2.bold())
                .foregroundStyle(.primary)
                .lineLimit(1)

            Text("Cada perfil guarda su propia colección y preferencias")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var savedProfilesSection: some View {
        if !savedAccounts.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Perfiles en este dispositivo")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(savedAccounts) { account in
                            let profileColor = AppTheme(rawValue: account.accentTheme)?.color ?? .indigo
                            Button {
                                isRegisterMode = false
                                emailInput = account.email
                                passwordInput = ""
                                errorMessage = nil
                                focusedField = .password
                            } label: {
                                VStack(spacing: 6) {
                                    if let data = account.profileImageData, let img = UIImage(data: data) {
                                        Image(uiImage: img)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 48, height: 48)
                                            .clipShape(Circle())
                                    } else {
                                        Circle()
                                            .fill(profileColor.opacity(0.2))
                                            .frame(width: 48, height: 48)
                                            .overlay(
                                                Text(String(account.name.prefix(1)).uppercased())
                                                    .font(.headline)
                                                    .foregroundStyle(profileColor)
                                            )
                                    }

                                    Text(account.name)
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                }
                                .frame(width: 76)
                                .padding(.vertical, 8)
                                .background(Color(.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private var formCard: some View {
        VStack(spacing: 14) {
            Picker("Modo", selection: $isRegisterMode) {
                Text("Iniciar sesión").tag(false)
                Text("Crear perfil").tag(true)
            }
            .pickerStyle(.segmented)

            if isRegisterMode {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Nombre del perfil")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    HStack(spacing: 10) {
                        Image(systemName: "person.fill")
                            .foregroundStyle(themeColor)
                        TextField("Ej. Ana", text: $nameInput)
                            .focused($focusedField, equals: .name)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .email }
                    }
                    .padding(12)
                    .background(Color(.systemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Correo electrónico")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    Image(systemName: "envelope.fill")
                        .foregroundStyle(themeColor)
                    TextField("ejemplo@correo.com", text: $emailInput)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focusedField, equals: .email)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .password }
                }
                .padding(12)
                .background(Color(.systemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Contraseña")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(themeColor)

                    if showPassword {
                        TextField("Mínimo 4 caracteres", text: $passwordInput)
                            .focused($focusedField, equals: .password)
                            .submitLabel(.go)
                            .onSubmit { handleAuthentication() }
                    } else {
                        SecureField("Mínimo 4 caracteres", text: $passwordInput)
                            .focused($focusedField, equals: .password)
                            .submitLabel(.go)
                            .onSubmit { handleAuthentication() }
                    }

                    Button {
                        showPassword.toggle()
                    } label: {
                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(12)
                .background(Color(.systemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            if let errorMessage {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text(errorMessage)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.caption.weight(.medium))
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button {
                handleAuthentication()
            } label: {
                Text(isRegisterMode ? "Crear perfil y entrar" : "Entrar")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(themeColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.top, 4)

            Button {
                focusedField = nil
                withAnimation {
                    AccountManager.loginAsGuest()
                }
            } label: {
                Text("Entrar como invitado")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 2)
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
    }

    private func handleAuthentication() {
        focusedField = nil
        let cleanEmail = emailInput.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cleanPassword = passwordInput.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanEmail.isEmpty, cleanEmail.contains("@") else {
            errorMessage = "Ingresa un correo electrónico válido."
            return
        }

        guard cleanPassword.count >= 4 else {
            errorMessage = "La contraseña debe tener al menos 4 caracteres."
            return
        }

        if isRegisterMode {
            let cleanName = nameInput.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleanName.isEmpty else {
                errorMessage = "Escribe un nombre para este perfil."
                return
            }

            withAnimation {
                switch AccountManager.register(name: cleanName, email: cleanEmail, password: cleanPassword) {
                case .success:
                    errorMessage = nil
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
        } else {
            withAnimation {
                switch AccountManager.login(email: cleanEmail, password: cleanPassword) {
                case .success:
                    errorMessage = nil
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}
