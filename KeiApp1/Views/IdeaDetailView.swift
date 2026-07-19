//
//  IdeaDetailView.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/03/24.
//

import SwiftUI

struct IdeaDetailView: View {
    
    @Binding var idea: Idea
    @State private var showEdit = false
    
    @ObservedObject var viewModel: IdeaViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Spacer()
                Button(action: {
                    withAnimation {
                        idea.isFavorite.toggle()
                        viewModel.updateIdea(idea)
                    }
                }){
                    Image(systemName: idea.isFavorite ? "heart.fill" : "heart")
                        .foregroundColor(idea.isFavorite ? .red : .gray)
                }
                
                RatingView(
                    rating: $idea.rating,
                    onUpdate: {
                        viewModel.updateIdea(idea)
                    }
                )
            }
            
            //タイトル欄
            VStack(alignment: .leading, spacing: 8) {
                Text("タイトル")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text(idea.title)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .font(.title)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .shadow(radius: 1)
            }
            
            //内容欄
            VStack(alignment: .leading, spacing: 8) {
                Text("内容")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                ScrollView {
                    Text(idea.content)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .padding()
                }
                .frame(height: 250)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .shadow(radius: 1)
            }
            
            //タグ
            VStack(alignment: .leading, spacing: 8) {
                Text("タグ")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text(idea.tag)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .font(.body)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .shadow(radius: 1)
            }
        }
        .padding(.horizontal)
        .padding(.top, 0)
        
        .navigationTitle("詳細")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            NavigationLink {
                EditIdeaView(
                    idea: $idea,
                    viewModel: viewModel
                )
            } label: {
                Image(systemName: "square.and.pencil")
            }
        }
    }
}

#Preview {
    IdeaDetailView(
        idea: .constant(
            Idea(
                title: "サンプル",
                content: "内容",
                tag: "学校"
            )
        ),
        viewModel: IdeaViewModel()
    )
}
