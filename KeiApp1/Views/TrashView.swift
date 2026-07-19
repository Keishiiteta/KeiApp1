//
//  TrashView.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/03/26.
//

import SwiftUI

struct TrashView: View {
    
    @ObservedObject var viewModel: IdeaViewModel
    @State private var showDeleteAllAlert = false
    @State private var showDeleteAlert = false
    @State private var deleteIndex: Int?
    
    var body: some View {
        VStack {
            if viewModel.trashIdeas.isEmpty {
                emptyTrashView
            } else {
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
                            //復元
                            Button {
                                viewModel.restoreIdea(at:IndexSet(integer: index))
                            } label: {
                                Label("復元", systemImage: "arrow.uturn.backward")
                            }
                            .tint(.green)
                            
                            //削除
                            Button {
                                deleteIndex = index
                                showDeleteAlert = true
                            } label: {
                                Label("削除", systemImage: "trash")
                            }
                            .tint(.red)
                            
                        }
                    }
                    
                    //ゴミ箱を空にする
                    Button(role: .destructive) {
                        showDeleteAllAlert = true
                    } label: {
                        Text("ゴミ箱を空にする")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.2))
                            .cornerRadius(10)
                    }
                }
            }
        }
        .navigationTitle("ゴミ箱")
        
        //1件だけ削除する時の確認アラート
        .alert("このネタを削除しますか？",
               isPresented: $showDeleteAlert
        ) {
            Button("削除", role: .destructive) {
                if let index = deleteIndex {
                    viewModel.deleteTrashIdea(at: IndexSet(integer: index)
                    )
                }
                deleteIndex = nil
            }
            Button("キャンセル", role: .cancel) {
                deleteIndex = nil
            }
        } message: {
            Text("この操作は取り消せません。")
        }
        
        //ゴミ箱を空にする時の確認アラート
        .alert("ゴミ箱を空にしますか？",isPresented: $showDeleteAllAlert
        ) {
            Button("削除", role: .destructive) {
                viewModel.deleteAllTrashIdeas()
            }
            Button("キャンセル", role: .cancel) {
            }
        } message: {
            Text("この操作は取り消せません。\nゴミ箱内のネタはすべて完全に削除されます。"
            )
        }
    }
    
    private var emptyTrashView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "trash")
                .font(.system(size: 55))
                .foregroundColor(.gray)
            
            Text("ゴミ箱は空です")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("削除したネタはここに表示されます。")
                .foregroundColor(.secondary)
            
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}


#Preview {
    TrashView(viewModel: IdeaViewModel())
}
