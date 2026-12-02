import SwiftUI
import CoreData
import PhotosUI

struct ProfileView: View {
    @AppStorage("currentUserEmail") private var currentUserEmail: String = ""
    @AppStorage("userName") private var userName: String = "Cinéfilo"
    @AppStorage("userBio") private var userBio: String = "Amante del cine y las buenas historias."
    @AppStorage("accentTheme") private var accentTheme: String = AppTheme.morado.rawValue
    @AppStorage("profileImageData") private var profileImageData: Data?

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Movie.title, ascending: true)],
        animation: .default
    )
    private var allMovies: FetchedResults<Movie>

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showLogoutAlert: Bool = false

    private var userMovies: [Movie] {
        allMovies.filter { ($0.ownerEmail ?? "") == currentUserEmail }
    }

    private var themeColor: Color {
        AppTheme(rawValue: accentTheme)?.color ?? .indigo
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [themeColor.opacity(0.14), Color(.systemGroupedBackground)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                Form {
                    Section {
                        VStack(spacing: 12) {
                            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                ZStack(alignment: .bottomTrailing) {
                                    if let data = profileImageData, let uiImage = UIImage(data: data) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 92, height: 92)
                                            .clipShape(Circle())
                                    } else {
                                        Circle()
                                            .fill(themeColor.opacity(0.18))
                                            .frame(width: 92, height: 92)
                                            .overlay(
                                                Image(systemName: "person.fill")
                                                    .font(.system(size: 40))
                                                    .foregroundStyle(themeColor)
                                            )
                                    }

                                    Image(systemName: "camera.circle.fill")
                                        .font(.title2)
                                        .foregroundStyle(themeColor)
                                        .background(Circle().fill(Color(.systemBackground)))
                                }
                            }

                            Text(userName.isEmpty ? "Cinéfilo" : userName)
                                .font(.title3.bold())
                                .foregroundStyle(.primary)
                                .lineLimit(1)

                            if !currentUserEmail.isEmpty && currentUserEmail != "invitado@local" {
                                Text(currentUserEmail)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }

                            HStack(spacing: 16) {
                                profileStat(value: userMovies.count, label: "Guardadas")
                                Divider().frame(height: 24)
                                profileStat(value: userMovies.filter { $0.status == "Vista" }.count, label: "Vistas")
                                Divider().frame(height: 24)
                                profileStat(value: userMovies.filter { $0.isFavorite }.count, label: "Favoritas")
                            }
                            .padding(.top, 4)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }

                    Section("Información del perfil") {
                        HStack {
                            Image(systemName: "person.text.rectangle")
                                .foregroundStyle(themeColor)
                            TextField("Tu nombre", text: $userName)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Label("Biografía", systemImage: "text.quote")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("Escribe algo sobre tus gustos de cine...", text: $userBio, axis: .vertical)
                                .lineLimit(2...4)
                        }
                    }

                    Section("Color de este perfil") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(AppTheme.allCases, id: \.self) { theme in
                                    let isSelected = (accentTheme == theme.rawValue)
                                    Button {
                                        withAnimation(.snappy) {
                                            accentTheme = theme.rawValue
                                            AccountManager.syncCurrentProfileChanges()
                                        }
                                    } label: {
                                        VStack(spacing: 6) {
                                            Circle()
                                                .fill(theme.color)
                                                .frame(width: 36, height: 36)
                                                .overlay(
                                                    Circle()
                                                        .stroke(Color.primary, lineWidth: isSelected ? 2.5 : 0)
                                                        .padding(-3)
                                                )
                                                .overlay(
                                                    Image(systemName: "checkmark")
                                                        .font(.caption.bold())
                                                        .foregroundStyle(.white)
                                                        .opacity(isSelected ? 1 : 0)
                                                )

                                            Text(theme.rawValue.capitalized)
                                                .font(.caption2)
                                                .foregroundStyle(isSelected ? .primary : .secondary)
                                                .lineLimit(1)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 6)
                        }
                    }

                    Section {
                        Button(role: .destructive) {
                            showLogoutAlert = true
                        } label: {
                            HStack {
                                Spacer()
                                Label("Cambiar de perfil / Cerrar sesión", systemImage: "person.2.badge.gearshape")
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Perfil")
            .onChange(of: userName) { _, _ in
                AccountManager.syncCurrentProfileChanges()
            }
            .onChange(of: userBio) { _, _ in
                AccountManager.syncCurrentProfileChanges()
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data),
                       let compressed = uiImage.jpegData(compressionQuality: 0.6) {
                        profileImageData = compressed
                        AccountManager.syncCurrentProfileChanges()
                    }
                }
            }
            .alert("Cambiar de perfil", isPresented: $showLogoutAlert) {
                Button("Cancelar", role: .cancel) { }
                Button("Salir del perfil", role: .destructive) {
                    withAnimation {
                        AccountManager.logout()
                    }
                }
            } message: {
                Text("Las películas y ajustes de \(userName) quedarán guardados en su perfil.")
            }
        }
    }

    private func profileStat(value: Int, label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.headline)
                .foregroundStyle(themeColor)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(minWidth: 64)
    }
}
