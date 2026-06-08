//
//  IdeaListView.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/03/21.
//

import Foundation
import SwiftUI
import Combine


struct IdeaListView: View {
    
    @ObservedObject var viewModel: IdeaViewModel
    @State private var showAddView = false
    @State private var selectedTag = "すべて"
    
    var uniqueTags: [String] {
        let tags = viewModel.ideas.map { $0.tag }
        
        return ["すべて"] + Array(Set(tags)).sorted()
    }
    
    var body: some View {
        NavigationView {
            
            VStack {
                
                //                Picker("タグ", selection: $selectedTag) {
                //                    Text("すべて")
                //                        .tag(IdeaTag?.none)
                //
                //                    ForEach(IdeaTag.allCases, id: \.self) { tag in
                //                        Text(tag.rawValue)
                //                            .tag(Optional(tag))
                //                    }
                //                }
                //                .pickerStyle(.segmented)
                //                .padding(.horizontal)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(uniqueTags, id: \.self) { tag in
                            Button {
                                selectedTag = tag
                            } label: {
                                Text(tag)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                
                                    .background(
                                        selectedTag == tag
                                        ? Color.blue
                                        : Color.gray.opacity(0.2)
                                    )
                                
                                    .foregroundColor(
                                        selectedTag == tag
                                        ? .white
                                        : .black
                                    )
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                List {
//                    let filteredIdeas = selectedTag == "すべて"
//                    ? viewModel.ideas
//                    : viewModel.ideas.filter { $0.tag == selectedTag }
                    
                    ForEach($viewModel.ideas) { $idea in
                            if selectedTag == "すべて" || idea.tag == selectedTag {
                                NavigationLink(destination: IdeaDetailView( idea: $idea,viewModel: viewModel)) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(idea.title)
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                    Text(idea.content)
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                        .lineLimit(1)
                                    Text(idea.tag)
                                        .font(.caption)
                                        .padding(4)
                                        .background(Color.gray.opacity(0.2))
                                        .cornerRadius(8)
                                }
                                .padding(.vertical, 4)
                                
                                Spacer()
                                
                                VStack {
                                    Button(action: {
                                        withAnimation {
                                            idea.isFavorite.toggle()
                                            viewModel.updateIdea(idea)
                                        }
                                    }){
                                        Image(systemName: idea.isFavorite ? "heart.fill" : "heart")
                                            .foregroundColor(idea.isFavorite ? .red : .gray)
                                    }
                                    .buttonStyle(.plain)
                                    
                                    RatingView(
                                        rating: $idea.rating,
                                        onUpdate: {
                                            viewModel.updateIdea(idea)
                                        }
                                    )
                                }
                            }
                        }
                    }
                }
                    .onDelete(perform: viewModel.deleteIdea)
                }
                .navigationTitle("ネタ一覧")
                .toolbar {
                    ToolbarItemGroup(placement: .navigationBarTrailing) {
                        
                        Button {
                            viewModel.sortByRating()
                        } label: {
                            Image(systemName: "star.fill")
                        }
                        Text("合計ネタ数: \(viewModel.ideas.count)")
                            .font(.caption)
                    }
                }
                
            }
        }
    }
}
//}

#Preview {
    IdeaListView(viewModel: IdeaViewModel())
}
