import SwiftUI
import PhotosUI

@available(iOS 16.0, *)
struct CrearPerfilView: View {
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var localizationManager: LocalizationManager
    @AppStorage("appFontSize") private var fontSize: Double = 16
    @Environment(\.dismiss) var dismiss
    
    @State private var nombre: String = ""
    @State private var apellido: String = ""
    @State private var correo: String = ""
    @State private var direccion: String = ""
    @State private var edad: String = ""
    @State private var telefono: String = ""
    @State private var fechaNacimiento: Date = Date()
    @State private var imagenSeleccionada: PhotosPickerItem?
    @State private var fotoPerfil: Image?
    @State private var fotoPerfilUIImage: UIImage?
    @State private var showLogoutConfirmation = false
    @State private var showSettings = false
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        ZStack {
            Color(UIColor { _ in
                themeManager.isDarkMode ? UIColor(white: 0.11, alpha: 1) : .systemGroupedBackground
            })
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // MARK: - Header
                HStack(spacing: 16) {
                    Text(localizationManager.translate("common.profile"))
                        .font(.system(size: fontSize + 1, weight: .semibold))
                        .foregroundStyle(themeManager.isDarkMode ? .white : .black)
                    
                    Spacer()
                    
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(themeManager.isDarkMode ? .white : .black)
                    }
                }
                .padding(.horizontal, 16)
                .frame(height: 56)
                .background(Color(UIColor { _ in
                    themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .systemBackground
                }))
                
                ScrollView {
                    VStack(spacing: 24) {
                        // MARK: - Foto Perfil
                        VStack(spacing: 12) {
                            if let foto = fotoPerfil {
                                foto
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 120, height: 120)
                                    .clipShape(Circle())
                                    .shadow(radius: 8)
                            } else {
                                Image(systemName: "person.crop.circle.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 120, height: 120)
                                    .foregroundColor(themeManager.isDarkMode ? .orange.opacity(0.4) : .gray.opacity(0.4))
                                    .shadow(radius: 4)
                            }
                            
                            PhotosPicker(
                                localizationManager.translate("profile.selectPhoto"),
                                selection: $imagenSeleccionada,
                                matching: .images
                            )
                            .font(.system(size: fontSize - 4, weight: .regular, design: .rounded))
                            .foregroundColor(themeManager.isDarkMode ? .orange : .blue)
                            .onChange(of: imagenSeleccionada) { _, newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                                       let uiImage = UIImage(data: data) {
                                        fotoPerfil = Image(uiImage: uiImage)
                                        fotoPerfilUIImage = uiImage
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        
                        // MARK: - Hide Keyboard
                        if isInputFocused {
                            HStack {
                                Spacer()
                                Button(action: { isInputFocused = false }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "keyboard.chevron.compact.down")
                                            .font(.system(size: fontSize - 2, weight: .semibold))
                                        Text(localizationManager.translate("support.hideKeyboard"))
                                            .font(.system(size: fontSize - 3, weight: .medium))
                                    }
                                    .foregroundColor(themeManager.isDarkMode ? .orange : .blue)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                }
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 4)
                            .background(Color(UIColor { _ in
                                themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .systemGray6
                            }))
                            .cornerRadius(8)
                            .padding(.horizontal)
                        }
                        
                        // MARK: - Form Fields
                        VStack(spacing: 12) {
                            TextField(localizationManager.translate("profile.name"), text: $nombre)
                                .focused($isInputFocused)
                                .foregroundColor(themeManager.isDarkMode ? .white : .black)
                                .padding()
                                .background(Color(UIColor { _ in
                                    themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .secondarySystemBackground
                                }))
                                .cornerRadius(10)
                            
                            TextField(localizationManager.translate("profile.lastName"), text: $apellido)
                                .focused($isInputFocused)
                                .foregroundColor(themeManager.isDarkMode ? .white : .black)
                                .padding()
                                .background(Color(UIColor { _ in
                                    themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .secondarySystemBackground
                                }))
                                .cornerRadius(10)
                            
                            TextField(localizationManager.translate("profile.email"), text: $correo)
                                .keyboardType(.emailAddress)
                                .focused($isInputFocused)
                                .foregroundColor(themeManager.isDarkMode ? .white : .black)
                                .padding()
                                .background(Color(UIColor { _ in
                                    themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .secondarySystemBackground
                                }))
                                .cornerRadius(10)
                            
                            TextField(localizationManager.translate("profile.address"), text: $direccion)
                                .focused($isInputFocused)
                                .foregroundColor(themeManager.isDarkMode ? .white : .black)
                                .padding()
                                .background(Color(UIColor { _ in
                                    themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .secondarySystemBackground
                                }))
                                .cornerRadius(10)
                            
                            TextField(localizationManager.translate("profile.age"), text: $edad)
                                .keyboardType(.numberPad)
                                .focused($isInputFocused)
                                .foregroundColor(themeManager.isDarkMode ? .white : .black)
                                .padding()
                                .background(Color(UIColor { _ in
                                    themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .secondarySystemBackground
                                }))
                                .cornerRadius(10)
                            
                            TextField(localizationManager.translate("profile.phone"), text: $telefono)
                                .keyboardType(.phonePad)
                                .focused($isInputFocused)
                                .foregroundColor(themeManager.isDarkMode ? .white : .black)
                                .padding()
                                .background(Color(UIColor { _ in
                                    themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .secondarySystemBackground
                                }))
                                .cornerRadius(10)
                            
                            DatePicker(localizationManager.translate("profile.birthDate"), selection: $fechaNacimiento, displayedComponents: .date)
                                .foregroundColor(themeManager.isDarkMode ? .white : .black)
                                .padding()
                                .background(Color(UIColor { _ in
                                    themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .secondarySystemBackground
                                }))
                                .cornerRadius(10)
                        }
                        .font(.system(size: fontSize - 1, weight: .regular))
                        .padding(.horizontal)
                        
                        // MARK: - Action Buttons
                        VStack(spacing: 12) {
                            Button(action: {
                                if let uiImage = fotoPerfilUIImage {
                                    print("📸 Iniciando carga de imagen...")
                                    userManager.uploadProfileImage(uiImage, userId: userManager.currentUser?.id.uuidString ?? "") { imageURL in
                                        print("📥 Callback recibido con URL: \(imageURL ?? "nil")")
                                        DispatchQueue.main.async {
                                            print("💾 Guardando perfil con URL: \(imageURL ?? "")")
                                            userManager.completarPerfil(
                                                nombre: nombre,
                                                apellido: apellido,
                                                correo: correo,
                                                direccion: direccion,
                                                edad: edad,
                                                telefono: telefono,
                                                fechaNacimiento: fechaNacimiento,
                                                profileImageURL: imageURL ?? ""
                                            )
                                            dismiss()
                                        }
                                    }
                                } else {
                                    print("⚠️ Sin imagen, guardando perfil sin foto")
                                    userManager.completarPerfil(
                                        nombre: nombre,
                                        apellido: apellido,
                                        correo: correo,
                                        direccion: direccion,
                                        edad: edad,
                                        telefono: telefono,
                                        fechaNacimiento: fechaNacimiento,
                                        profileImageURL: ""
                                    )
                                    dismiss()
                                }
                            }) {
                                HStack(spacing: 10) {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text(localizationManager.translate("profile.save"))
                                        .font(.system(size: fontSize, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(themeManager.isDarkMode ? .orange : .blue))
                                .cornerRadius(12)
                            }
                            
                            Button(action: { showLogoutConfirmation = true }) {
                                HStack(spacing: 10) {
                                    Image(systemName: "rectangle.portrait.and.arrow.right")
                                    Text(localizationManager.translate("settings.logout"))
                                        .font(.system(size: fontSize, weight: .semibold))
                                }
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(UIColor { _ in
                                    themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : UIColor(white: 0.95, alpha: 1)
                                }))
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom)
                    }
                }
            }
        }
        .alert(localizationManager.translate("settings.logout"), isPresented: $showLogoutConfirmation) {
            Button(localizationManager.translate("cancel"), role: .cancel) {}
            Button(localizationManager.translate("settings.logout"), role: .destructive) {
                userManager.logout()
            }
        } message: {
            Text(localizationManager.translate("settings.logoutConfirmation"))
        }
        .navigationDestination(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(themeManager)
                .environmentObject(localizationManager)
                .environmentObject(userManager)
        }
        .onAppear {
            cargarDatosUsuario()
        }
    }
    
    private func cargarDatosUsuario() {
        if let usuario = userManager.currentUser {
            nombre = usuario.name
            correo = usuario.email
        }
    }
}

@available(iOS 16.0, *)
struct CrearPerfilView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            CrearPerfilView()
                .environmentObject(UserManager())
                .environmentObject(ThemeManager())
                .environmentObject(LocalizationManager())
                .preferredColorScheme(.light)
                .previewDisplayName("Modo Claro")
            
            CrearPerfilView()
                .environmentObject(UserManager())
                .environmentObject(ThemeManager())
                .environmentObject(LocalizationManager())
                .preferredColorScheme(.dark)
                .previewDisplayName("Modo Oscuro")
        }
    }
}
