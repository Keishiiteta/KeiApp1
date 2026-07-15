//
//  LoginView.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/06/20.
//

import SwiftUI
import FirebaseAuth


struct LoginView: View {
    
    @FocusState private var isTextFieldFocused: Bool
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("ネタ帳アプリ")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("ログインまたは新規登録")
                    .font(.title2)
                
                VStack(alignment: .leading) {
                    Text("メールアドレス")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    TextField("", text: $email)
                        .textFieldStyle(.roundedBorder)
                        .focused($isTextFieldFocused)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("パスワード")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        
                        if showPassword {
                            TextField("", text: $password)
                                .focused($isTextFieldFocused)
                        } else {
                            SecureField("", text: $password)
                                .focused($isTextFieldFocused)
                        }
                        
                        Button {
                            showPassword.toggle()
                        } label: {
                            Image(systemName: showPassword ? "eye" : "eye.slash")
                        }
                    }
                    .padding()
                    .overlay(RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3))
                    )
                    
                    Text("英数字8文字以上を推奨")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                
                Button {
                    isTextFieldFocused = false
                    
                    authViewModel.signIn(
                        email: email,
                        password: password
                    )
                } label: {
                    Text("ログイン")
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                
                Button{
                    isTextFieldFocused = false
                    
                    authViewModel.signUp(
                        email: email,
                        password: password
                    )
                } label: {
                    Text("新規登録")
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(10)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                
                Spacer()
            }
            .padding()
            
            .alert("ログインエラー", isPresented: $authViewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(authViewModel.errorMessage)
            }
        }
        .onTapGesture {
            isTextFieldFocused = false
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
