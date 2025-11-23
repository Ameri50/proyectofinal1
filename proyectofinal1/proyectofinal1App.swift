import SwiftUI
import FirebaseCore

// MARK: - FontSizeManager
@MainActor
class AppFontSizeManager: ObservableObject {
    @Published var fontSize: Double = 16 {
        didSet {
            UserDefaults.standard.set(fontSize, forKey: "fontSize")
            UserDefaults.standard.synchronize()
        }
    }
    
    static let shared = AppFontSizeManager()
    
    init() {
        let saved = UserDefaults.standard.double(forKey: "fontSize")
        self.fontSize = saved > 0 ? saved : 16
    }
    
    func setSmall() { fontSize = 14 }
    func setMedium() { fontSize = 16 }
    func setLarge() { fontSize = 18 }
    func setXLarge() { fontSize = 20 }
    func reset() { fontSize = 16 }
}

// MARK: - Main App
@main
struct proyectofinal1App: App {
    // ✅ Registrar AppDelegate para Firebase
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    // ✅ Managers globales
    @StateObject private var cartManager = CartManager()
    @StateObject private var themeManager = ThemeManager()
    @StateObject private var fontSizeManager = AppFontSizeManager.shared
    @StateObject private var userManager = UserManager()
    @StateObject private var localizationManager = LocalizationManager()
    
    // ✅ Estado de inicialización
    @State private var isInitialized = false
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if !isInitialized {
                    // Splash screen mientras inicializa
                    VStack {
                        Image(systemName: "bag.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                        
                        Text("Tienda Apple")
                            .font(.title)
                            .fontWeight(.bold)
                    }
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                isInitialized = true
                            }
                        }
                    }
                } else {
                    ContentView()
                        .environmentObject(cartManager)
                        .environmentObject(themeManager)
                        .environmentObject(fontSizeManager)
                        .environmentObject(userManager)
                        .environmentObject(localizationManager)
                        .preferredColorScheme(themeManager.isDarkMode ? .dark : .light)
                }
            }
        }
    }
}
