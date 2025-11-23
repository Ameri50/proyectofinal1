import SwiftUI
import Combine
import FirebaseFirestore
import FirebaseStorage
import UIKit

class UserManager: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: AppUser?
    
    @AppStorage("userEmail") private var storedEmail: String = ""
    @AppStorage("userName") private var storedName: String = ""
    @AppStorage("isLoggedIn") private var storedIsLoggedIn: Bool = false
    @AppStorage("userLastName") private var storedLastName: String = ""
    @AppStorage("userAddress") private var storedAddress: String = ""
    @AppStorage("userAge") private var storedAge: String = ""
    @AppStorage("userPhone") private var storedPhone: String = ""
    @AppStorage("userBirthdate") private var storedBirthdate: Double = 0
    @AppStorage("userProfileImage") private var storedProfileImage: String = ""
    
    init() {
        checkSavedSession()
    }
    
    func login(email: String, name: String) {
        let user = AppUser(
            id: UUID(),
            name: name,
            email: email,
            isGuest: email == "guest@email.com"
        )
        
        DispatchQueue.main.async { [weak self] in
            self?.currentUser = user
            self?.isAuthenticated = true
            self?.storedEmail = email
            self?.storedName = name
            self?.storedIsLoggedIn = true
        }
        
        print("✅ Usuario autenticado: \(name) (\(email))")
    }
    
    func logout() {
        DispatchQueue.main.async { [weak self] in
            self?.currentUser = nil
            self?.isAuthenticated = false
            self?.storedEmail = ""
            self?.storedName = ""
            self?.storedIsLoggedIn = false
            self?.storedLastName = ""
            self?.storedAddress = ""
            self?.storedAge = ""
            self?.storedPhone = ""
            self?.storedBirthdate = 0
            self?.storedProfileImage = ""
        }
        
        print("👋 Usuario cerró sesión")
    }
    
    func updateUserProfile(name: String) {
        guard var user = currentUser else { return }
        
        DispatchQueue.main.async { [weak self] in
            user.name = name
            self?.currentUser = user
            self?.storedName = name
        }
        
        print("🔄 Perfil actualizado: \(name)")
    }
    
    func uploadProfileImage(_ image: UIImage, userId: String, completion: @escaping (String?) -> Void) {
        let storage = Storage.storage()
        let storageRef = storage.reference().child("profile_images/\(userId).jpg")
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            print("❌ Error al convertir imagen a JPEG")
            completion(nil)
            return
        }
        
        DispatchQueue.global(qos: .background).async {
            storageRef.putData(imageData) { _, error in
                if let error = error {
                    print("❌ Error subiendo imagen: \(error)")
                    completion(nil)
                    return
                }
                
                storageRef.downloadURL { url, error in
                    if let error = error {
                        print("❌ Error obteniendo URL: \(error)")
                        completion(nil)
                        return
                    }
                    
                    if let downloadURL = url {
                        let urlString = downloadURL.absoluteString
                        print("✅ Imagen subida: \(urlString)")
                        completion(urlString)
                    }
                }
            }
        }
    }
    
    func completarPerfil(nombre: String, apellido: String, correo: String, direccion: String, edad: String, telefono: String, fechaNacimiento: Date, profileImageURL: String = "") {
        let trimmedName = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLast = apellido.trimmingCharacters(in: .whitespacesAndNewlines)
        let fullName = [trimmedName, trimmedLast].filter { !$0.isEmpty }.joined(separator: " ")
        let trimmedEmail = correo.trimmingCharacters(in: .whitespacesAndNewlines)

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            var updatedUser: AppUser
            
            if let current = self.currentUser {
                updatedUser = AppUser(
                    id: current.id,
                    name: fullName.isEmpty ? current.name : fullName,
                    email: trimmedEmail.isEmpty ? current.email : trimmedEmail,
                    isGuest: current.isGuest
                )
            } else {
                updatedUser = AppUser(
                    id: UUID(),
                    name: fullName.isEmpty ? "Usuario" : fullName,
                    email: trimmedEmail,
                    isGuest: false
                )
            }
            
            updatedUser.apellido = trimmedLast
            updatedUser.direccion = direccion
            updatedUser.edad = edad
            updatedUser.telefono = telefono
            updatedUser.fechaNacimiento = fechaNacimiento
            updatedUser.profileImageURL = profileImageURL
            
            self.currentUser = updatedUser
            self.isAuthenticated = true
            
            if !fullName.isEmpty { self.storedName = fullName }
            if !trimmedEmail.isEmpty { self.storedEmail = trimmedEmail }
            self.storedLastName = trimmedLast
            self.storedAddress = direccion
            self.storedAge = edad
            self.storedPhone = telefono
            self.storedBirthdate = fechaNacimiento.timeIntervalSince1970
            if !profileImageURL.isEmpty { self.storedProfileImage = profileImageURL }
        }
        
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self else { return }
            let db = Firestore.firestore()
            do {
                if let user = self.currentUser {
                    try db.collection("usuarios").document(user.id.uuidString).setData(from: user)
                    print("✅ Datos guardados en Firestore")
                }
            } catch {
                print("❌ Error guardando en Firestore: \(error)")
            }
        }

        print("✅ Perfil completado/actualizado")
    }
    
    private func checkSavedSession() {
        if storedIsLoggedIn && !storedEmail.isEmpty && !storedName.isEmpty {
            var user = AppUser(
                id: UUID(),
                name: storedName,
                email: storedEmail,
                isGuest: storedEmail == "guest@email.com"
            )
            
            user.apellido = storedLastName
            user.direccion = storedAddress
            user.edad = storedAge
            user.telefono = storedPhone
            user.profileImageURL = storedProfileImage
            if storedBirthdate > 0 {
                user.fechaNacimiento = Date(timeIntervalSince1970: storedBirthdate)
            }
            
            DispatchQueue.main.async { [weak self] in
                self?.currentUser = user
                self?.isAuthenticated = true
            }
            
            print("🔄 Sesión restaurada para: \(storedName)")
        }
    }
}

// MARK: - AppUser Model

struct AppUser: Identifiable, Codable {
    let id: UUID
    var name: String
    var email: String
    var isGuest: Bool
    let createdAt: Date
    
    var apellido: String = ""
    var direccion: String = ""
    var edad: String = ""
    var telefono: String = ""
    var fechaNacimiento: Date?
    var profileImageURL: String = ""
    
    init(id: UUID, name: String, email: String, isGuest: Bool = false) {
        self.id = id
        self.name = name
        self.email = email
        self.isGuest = isGuest
        self.createdAt = Date()
        self.apellido = ""
        self.direccion = ""
        self.edad = ""
        self.telefono = ""
        self.fechaNacimiento = nil
        self.profileImageURL = ""
    }
    
    var displayName: String {
        isGuest ? "Invitado" : name
    }
    
    var isValidEmail: Bool {
        email.contains("@") && email.contains(".")
    }
}
