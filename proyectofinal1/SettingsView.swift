import SwiftUI

struct SettingsView: View {
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("appFontSize") private var appFontSize: Double = 16

    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var localizationManager: LocalizationManager
    @EnvironmentObject var fontSizeManager: AppFontSizeManager

    @StateObject private var imageUploader = FirebaseImageUploader.shared

    @State private var showThemePicker = false
    @State private var showUploadAlert = false
    @State private var uploadMessage = ""
    @State private var showLogoutConfirmation = false

    var body: some View {
        ZStack {
            Color(UIColor { _ in
                themeManager.isDarkMode ? UIColor(white: 0.11, alpha: 1) : .systemBackground
            })
            .ignoresSafeArea()

            VStack(spacing: 0) {
                headerSection

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        profileSection
                        themeSection
                        fontSizeSection
                        notificationsSection
                        toolsSection
                        privacySection
                        infoSection
                        logoutSection
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)
                    .padding(.bottom, 30)
                }
            }
        }
        .alert(localizationManager.translate("settings.firebaseAlert"), isPresented: $showUploadAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(uploadMessage)
        }
        .alert(localizationManager.translate("settings.logout"), isPresented: $showLogoutConfirmation) {
            Button(localizationManager.translate("cancel"), role: .cancel) {}
            Button(localizationManager.translate("settings.logout"), role: .destructive) {
                userManager.logout()
            }
        } message: {
            Text(localizationManager.translate("settings.logoutConfirmation"))
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        HStack {
            Spacer()

            Text(localizationManager.translate("settings.title"))
                .font(.system(size: appFontSize + 1, weight: .semibold))
                .foregroundStyle(themeManager.isDarkMode ? .white : .black)

            Spacer()
        }
        .frame(height: 56)
        .background(Color(UIColor { _ in
            themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .systemBackground
        }))
    }

    // MARK: - Perfil
    private var profileSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundStyle(.orange)

            VStack(spacing: 4) {
                Text(userManager.currentUser?.name ?? "Usuario")
                    .font(.system(size: appFontSize + 2, weight: .semibold))
                    .foregroundColor(themeManager.isDarkMode ? .white : .black)

                Text(userManager.currentUser?.email ?? "email@example.com")
                    .font(.system(size: appFontSize - 2))
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color(UIColor { _ in
            themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .white
        }))
        .cornerRadius(12)
    }

    // MARK: - Tema
    private var themeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(localizationManager.translate("settings.appearance"))

            Button(action: { showThemePicker.toggle() }) {
                settingRow(
                    icon: "paintbrush.fill",
                    title: localizationManager.translate("settings.theme"),
                    value: themeManager.isDarkMode ? localizationManager.translate("settings.dark") : localizationManager.translate("settings.light")
                )
            }
        }
        .sheet(isPresented: $showThemePicker) {
            ThemePickerSheet()
                .environmentObject(themeManager)
                .environmentObject(localizationManager)
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: - Tamaño de fuente
    private var fontSizeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(localizationManager.translate("settings.textSize"))

            VStack(spacing: 16) {
                HStack {
                    Text("A").font(.system(size: 14))

                    Slider(value: $appFontSize, in: 12...24, step: 1)
                        .tint(.orange)
                        .onChange(of: appFontSize) { _, newValue in
                            fontSizeManager.fontSize = newValue
                        }

                    Text("A").font(.system(size: 20, weight: .bold))
                }

                Text(localizationManager.translate("settings.currentSize") + ": \(Int(appFontSize))px")
                    .font(.system(size: appFontSize - 2))
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color(UIColor { _ in
                themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .white
            }))
            .cornerRadius(12)
        }
    }

    // MARK: - Notificaciones
    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(localizationManager.translate("settings.notifications"))

            Toggle(isOn: $notificationsEnabled) {
                HStack(spacing: 12) {
                    Image(systemName: "bell.fill")
                        .foregroundColor(.orange)
                        .frame(width: 24)

                    Text(localizationManager.translate("settings.enableNotifications"))
                        .font(.system(size: appFontSize))
                        .foregroundColor(themeManager.isDarkMode ? .white : .black)
                }
            }
            .tint(.orange)
            .padding()
            .background(Color(UIColor { _ in
                themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .white
            }))
            .cornerRadius(12)
        }
    }

    // MARK: - Herramientas Firebase
    private var toolsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(localizationManager.translate("settings.firebaseTools"))

            VStack(spacing: 12) {
                Button(action: {
                    imageUploader.uploadAllImagesAndUpdateProducts { success in
                        uploadMessage = success ?
                            localizationManager.translate("settings.uploadSuccess") :
                            localizationManager.translate("settings.uploadError")
                        showUploadAlert = true
                    }
                }) {
                    settingRow(icon: "photo.stack.fill", title: localizationManager.translate("settings.uploadImages"))
                }
                .disabled(imageUploader.isUploading)

                Button(action: {
                    FirebaseProductSync.shared.syncAllProducts { success in
                        uploadMessage = success ?
                            localizationManager.translate("settings.syncSuccess") :
                            localizationManager.translate("settings.syncError")
                        showUploadAlert = true
                    }
                }) {
                    settingRow(icon: "square.stack.3d.up.fill", title: localizationManager.translate("settings.syncProducts"))
                }
            }
        }
    }

    // MARK: - Privacidad
    private var privacySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(localizationManager.translate("settings.privacy"))

            VStack(spacing: 12) {
                settingRow(icon: "lock.fill", title: localizationManager.translate("settings.privacyPolicy"))
                settingRow(icon: "doc.text.fill", title: localizationManager.translate("settings.termsOfService"))
            }
        }
    }

    // MARK: - Información
    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(localizationManager.translate("settings.information"))

            VStack(spacing: 12) {
                settingRow(icon: "info.circle.fill", title: localizationManager.translate("settings.about"), value: "v1.0.0")
                settingRow(icon: "envelope.fill", title: localizationManager.translate("settings.support"))
            }
        }
    }

    // MARK: - Cerrar Sesión
    private var logoutSection: some View {
        Button(action: { showLogoutConfirmation = true }) {
            HStack(spacing: 12) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .foregroundColor(.red)
                    .frame(width: 24)

                Text(localizationManager.translate("settings.logout"))
                    .font(.system(size: appFontSize, weight: .semibold))
                    .foregroundColor(.red)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.red.opacity(0.4))
            }
            .padding()
            .background(Color(UIColor { _ in
                themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : UIColor(white: 0.95, alpha: 1)
            }))
            .cornerRadius(12)
        }
    }

    // MARK: - Componentes auxiliares
    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: appFontSize + 2, weight: .semibold))
            .foregroundColor(themeManager.isDarkMode ? .white : .black)
            .padding(.horizontal, 4)
    }

    private func settingRow(icon: String, title: String, value: String = "") -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.orange)
                .frame(width: 24)

            Text(title)
                .font(.system(size: appFontSize))
                .foregroundColor(themeManager.isDarkMode ? .white : .black)

            Spacer()

            if !value.isEmpty {
                Text(value)
                    .font(.system(size: appFontSize - 2))
                    .foregroundColor(.gray)
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(.gray.opacity(0.4))
        }
        .padding()
        .background(Color(UIColor { _ in
            themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .white
        }))
        .cornerRadius(12)
    }
}

// MARK: - Vistas auxiliares
struct ThemePickerSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var localizationManager: LocalizationManager

    var body: some View {
        VStack(spacing: 20) {
            Text(localizationManager.translate("settings.theme"))
                .font(.headline)
            Button(localizationManager.translate("settings.light")) { themeManager.isDarkMode = false }
            Button(localizationManager.translate("settings.dark")) { themeManager.isDarkMode = true }
        }
        .padding()
    }
}
