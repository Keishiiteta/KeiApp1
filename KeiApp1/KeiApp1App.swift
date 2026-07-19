//
//  KeiApp1App.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/03/21.
//

import SwiftUI
import FirebaseCore
import FirebaseAuth

@main
struct KeiApp1App: App {
    
    @StateObject private var authViewModel = AuthViewModel()
    
    init() {
        FirebaseApp.configure()
        
        //        Auth.auth().signInAnonymously { result, error in
        //            if let error = error {
        //                print("ログイン失敗: \(error)")
        //            } else {
        //                print("匿名ログイン成功")
        //            }
        //        }
    }
    
    var body: some Scene {
        WindowGroup {
            Group {
                if authViewModel.isLoggedIn {
                    ContentView()
                } else {
                    LoginView()
                }
            }
            .environmentObject(authViewModel)
        }
    }
}
