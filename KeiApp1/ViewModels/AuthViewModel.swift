//
//  AuthViewModel.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/06/20.
//

import Foundation
import FirebaseAuth
import Combine

class AuthViewModel: ObservableObject {
    
    @Published var isLoggedIn: Bool
    
    init() {
        self.isLoggedIn = Auth.auth().currentUser != nil
    }
    
    func signUp(email: String, password: String) {
        Auth.auth().createUser(
            withEmail: email,
            password: password
        ) { result, error in
            if let error = error {
                print("登録失敗: \(error.localizedDescription)")
            } else {
                print("登録成功")
                DispatchQueue.main.async {
                    self.isLoggedIn = true
                }
            }
        }
    }
    
    @Published var errorMessage = ""
    @Published var showError = false
    
    func signIn(email: String, password: String) {
        Auth.auth().signIn(
            withEmail: email,
            password: password
        ) { result, error in
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "メールアドレスまたはパスワードが正しくありません。"
                    self.showError = true
                }
                print("ログイン失敗: \(error.localizedDescription)")
            } else {
                DispatchQueue.main.async {
                    self.isLoggedIn = true
                }
                print("ログイン成功")
            }
        }
    }
    
    func signOut() {
        do {
            try Auth.auth().signOut()
            
            DispatchQueue.main.async {
                self.isLoggedIn = false
            }
        } catch {
            print("ログアウト失敗")
        }
    }
}
