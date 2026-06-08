//
//  SettingView.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/03/25.
//

import SwiftUI

struct SettingView: View {
    @ObservedObject var viewModel: IdeaViewModel
    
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
