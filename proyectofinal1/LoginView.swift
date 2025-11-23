import SwiftUI

struct LoginView: View {
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var localizationManager: LocalizationManager
    @AppStorage("appFontSize") private var fontSize: Double = 16
    
    @State private var email = ""
    @State private var name = ""
    @State private var showError = false
    @State private var showTerms = false
    @State private var termsAccepted = false
    @State private var errorMessage = ""
    
    var body: some View {
        ZStack {
            // Fondo dinámico
            Color(UIColor { _ in
                themeManager.isDarkMode ? UIColor(white: 0.11, alpha: 1) : .systemBackground
            })
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Logo
                VStack(spacing: 8) {
                    Image(systemName: "bag.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                    
                    Text("MiApp")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(themeManager.isDarkMode ? .white : .black)
                }
                .padding(.top, 40)
                
                Spacer()
                
                // Formulario
                VStack(spacing: 16) {
                    TextField(localizationManager.translate("profile.name"), text: $name)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: fontSize))
                        .foregroundColor(themeManager.isDarkMode ? .white : .black)
                    
                    TextField(localizationManager.translate("profile.email"), text: $email)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.emailAddress)
                        .font(.system(size: fontSize))
                        .foregroundColor(themeManager.isDarkMode ? .white : .black)
                    
                    // Términos
                    HStack {
                        Button(action: { showTerms = true }) {
                            Text(localizationManager.translate("login.termsAndConditions"))
                                .underline()
                                .font(.system(size: fontSize - 2))
                                .foregroundColor(.blue)
                        }
                        Spacer()
                        Image(systemName: termsAccepted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(termsAccepted ? .green : .gray)
                            .onTapGesture { termsAccepted.toggle() }
                    }
                    .padding(.horizontal)
                    
                    // Error
                    if showError {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.system(size: fontSize - 2))
                    }
                    
                    // Login Button
                    Button(action: loginAction) {
                        Text(localizationManager.translate("login.signIn"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                            .font(.system(size: fontSize, weight: .bold))
                    }
                    .disabled(!termsAccepted || email.isEmpty || name.isEmpty)
                    .opacity(termsAccepted && !email.isEmpty && !name.isEmpty ? 1 : 0.5)
                    
                    Divider()
                        .background(themeManager.isDarkMode ? Color.gray.opacity(0.3) : Color.gray)
                    
                    // Guest Login
                    Button(action: guestLoginAction) {
                        Text(localizationManager.translate("login.continueAsGuest"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.gray.opacity(0.2))
                            .foregroundColor(themeManager.isDarkMode ? .white : .primary)
                            .cornerRadius(10)
                            .font(.system(size: fontSize, weight: .bold))
                    }
                }
                .padding(.horizontal)
                
                Spacer()
            }
            
            // Terms Sheet
            if showTerms {
                VStack {
                    Text(localizationManager.translate("login.termsAndConditions"))
                        .font(.headline)
                        .foregroundColor(themeManager.isDarkMode ? .white : .black)
                    
                    ScrollView {
                        Text(localizationManager.translate("login.termsPlaceholder"))
                            .font(.system(size: fontSize - 2))
                            .foregroundColor(themeManager.isDarkMode ? .white : .black)
                    }
                    
                    Button(localizationManager.translate("login.close")) { showTerms = false }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .font(.system(size: fontSize, weight: .bold))
                }
                .padding()
                .background(Color(UIColor { _ in
                    themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : .white
                }))
                .cornerRadius(12)
                .padding()
            }
        }
        .preferredColorScheme(themeManager.isDarkMode ? .dark : .light)
    }
    
    // MARK: - Login Actions
    private func loginAction() {
        print("🔵 Iniciando login con email: \(email)")
        userManager.login(email: email, name: name)
        print("✅ Login completado")
    }
    
    private func guestLoginAction() {
        print("🔵 Iniciando login como invitado")
        userManager.login(email: "guest@email.com", name: localizationManager.translate("login.guest"))
        print("✅ Login como invitado completado")
    }
}

#Preview {
    LoginView()
        .environmentObject(UserManager())
        .environmentObject(ThemeManager())
        .environmentObject(LocalizationManager())
}
