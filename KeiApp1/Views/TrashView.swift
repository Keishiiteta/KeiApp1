//
//  TrashView.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/03/26.
//

import SwiftUI

struct TrashView: View {
    @ObservedObject var viewModel: IdeaViewModel
    @State private var showAlert = false
    
    var body: some View {
        VStack {
            List {
                ForEach(Array(viewModel.trashIdeas.enumerated()), id: \.element.id) { index, idea in
                    VStack(alignment: .leading) {
                        Text(idea.title)
                            .font(.title3)
                            .fontWeight(.semibold)
                        Text(idea.content)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .lineLimit(1)
                    }
                    .padding(.vertical, 4)
                    
                    .swipeActions {
                        Button {
                            viewModel.restoreIdea(at:IndexSet(integer: index))
                        } label: {
                            Label("復元", systemImage: "arrow.uturn.backward")
                        }
                        .tint(.green)
                    }
                }
                
                Button(role: .destructive) {
                    showAlert = true
                } label: {
                    Text("ゴミ箱を空にする")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.2))
                        .cornerRadius(10)
                }
                .alert("本当にゴミ箱を空にしますか？", isPresented: $showAlert) {
                    Button("削除", role: .destructive) {
                        viewModel.trashIdeas.removeAll()
                    }
                    Button("キャンセル", role: .cancel) {}
                }
            }
            .navigationTitle("ゴミ箱")
        }
    }
    
    func deleteForever(at offsets: IndexSet) {
        viewModel.trashIdeas.remove(atOffsets: offsets)
    }
}

#Preview {
    TrashView(viewModel: IdeaViewModel())
}
