//
//  ContentView.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/03/21.
//

import SwiftUI

struct ContentView: View {
    @StateObject var viewModel = IdeaViewModel()
    
    var body: some View {
        TabView {
            IdeaListView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "crown")
                    Text("一覧表示")
                }
            AddIdeaView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "pencil")
                    Text("追加画面")
                }
            SettingView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "gear")
                    Text("設定")
                }
        }
        }
    }

#Preview {
    ContentView()
}
