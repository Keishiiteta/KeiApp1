//
//  SettingView.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/03/25.
//

import SwiftUI

struct SettingView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @ObservedObject var viewModel: IdeaViewModel
    @State private var showLogoutAlert = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("設定")
                    .font(.title)
                
                NavigationLink {
                    TrashView(viewModel: viewModel)
                } label: {
                    HStack {
                        Image(systemName: "trash")
                        Text("ゴミ箱")
                    }
                }
                .font(.title3)
                .padding()
                
                Button("ログアウト") {
                    showLogoutAlert = true
                }
                .foregroundColor(.red)
                .alert("ログアウト", isPresented: $showLogoutAlert) {
                    Button("キャンセル", role: .cancel) {}
                    
                    Button("ログアウト", role: .destructive) {
                        authViewModel.signOut()
                    }
                } message: {
                    Text("ログアウトしますか?")
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("設定")
        }
    }
}

#Preview {
    SettingView(viewModel: IdeaViewModel())
}
