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
    @State private var selectedTag = "すべて"
    @State private var searchText = ""
    
    
    //登録されているタグ
    var uniqueTags: [String] {
        let tags = viewModel.ideas.map { $0.tag }
        
        return ["すべて"] + Array(Set(tags)).sorted()
    }
    
    //タグと検索条件に一致するか確認
    private func shouldShowIdea(_ idea: Idea) -> Bool {
        //タグが一致しているか
        let matchesTag =
        selectedTag == "すべて" ||
        idea.tag == selectedTag
        
        //検索文字が一致しているか
        let matchesSearch =
        searchText.isEmpty ||
        idea.title.localizedCaseInsensitiveContains(searchText) ||
        idea.content.localizedCaseInsensitiveContains(searchText) ||
        idea.tag.localizedCaseInsensitiveContains(searchText)
        
        //両方に一致したら表示
        return matchesTag && matchesSearch
    }
    
    //タグと検索条件に一致するネタ
    private var filteredIdeas: [Idea] {
        viewModel.ideas.filter { idea in
            shouldShowIdea(idea)
        }
    }
    
    var body: some View {
        NavigationView {
            
            VStack(spacing: 0) {
                
                //                List {
                ////                    let filteredIdeas = selectedTag == "すべて"
                ////                    ? viewModel.ideas
                ////                    : viewModel.ideas.filter { $0.tag == selectedTag }
                //
                //                    ForEach($viewModel.ideas) { $idea in
                
                //タグ選択
                if !viewModel.ideas.isEmpty {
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
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                    }
                }
                
                //ネタが1件もない場合
                if viewModel.ideas.isEmpty {
                    emptyIdeasView
                    //ネタはあるが、検索・タグに一致しない場合
                } else if filteredIdeas.isEmpty {
                    noSearchResultsView
                    //表示するネタがある場合
                } else {
                    List {
                        ForEach(filteredIdeas) { idea in
                            if let ideaIndex = viewModel.ideas.firstIndex(
                                where: { $0.id == idea.id }
                            ) {
                                
                                NavigationLink {
                                    IdeaDetailView(
                                        idea: $viewModel.ideas[ideaIndex],
                                        viewModel: viewModel
                                    )
                                } label: {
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
                                                .background(Color.gray.opacity(0.2)
                                                )
                                                .cornerRadius(8)
                                        }
                                        .padding(.vertical, 4)
                                        
                                        Spacer()
                                        
                                        VStack {
                                            Image(
                                                systemName: idea.isFavorite ? "heart.fill" : "heart"
                                            )
                                            .foregroundColor(idea.isFavorite ? .red : .gray
                                            )
                                            
                                            HStack(spacing: 2) {
                                                ForEach(1...5, id: \.self) { starIndex in
                                                    Image(
                                                        systemName: starIndex <= idea.rating ? "star.fill" : "star"
                                                    )
                                                    .foregroundColor(.yellow)
                                                    .font(.caption)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .onDelete{ offsets in deleteFilteredIdeas(at: offsets)
                        }
                    }
                }
            }
            .navigationTitle("ネタ一覧")
            //検索機能
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "タイトル・内容・タグを検索"
            )
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    
                    Button {
                        viewModel.toggleSort()
                    } label: {
                        Image(systemName: "star.fill")
                            .foregroundColor(viewModel.isSortedByRating ? .yellow : .gray
                            )
                    }
                    Text("合計ネタ数: \(viewModel.ideas.count)")
                        .font(.caption)
                }
            }
            
        }
    }
    
    //検索中の削除
    private func deleteFilteredIdeas(at offsets: IndexSet) {
        let ideasToDelete = offsets.map { offset in
            filteredIdeas[offset]
        }
        
        for idea in ideasToDelete {
            viewModel.deleteIdea(idea)
        }
    }
    
    //ネタが0件の時の画面
    private var emptyIdeasView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 55))
                .foregroundColor(.yellow)
            
            Text("まだネタがありません")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("日常で起きた面白い出来事や、\n"
                 + "あとで誰かに話したいことを\n"
                 + "記録してみよう！"
            )
            .font(.subheadline)
            .foregroundColor(.secondary)
            .multilineTextAlignment(.center)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("サンプル")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("言い間違い")
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("先生が授業中に面白い言い間違いをした。")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("学校")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.gray.opacity(0.2)
                    )
                    .cornerRadius(8)
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding()
            .background(
                Color(.secondarySystemBackground)
            )
            .cornerRadius(12)
            .padding(.horizontal)
            
            Spacer()
        }
        .padding()
    }
    
    //検索結果が0件の時の画面
    private var noSearchResultsView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "magnifyingglass")
                .font(.system(size: 45))
                .foregroundColor(.secondary)
            
            Text("ネタが見つかりません")
                .font(.title3)
                .fontWeight(.semibold)
            
            Text("検索文字やタグを変更してみてください")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Button("絞り込みを解除") {
                searchText = ""
                selectedTag = "すべて"
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}

#Preview {
    IdeaListView(
        viewModel: IdeaViewModel()
    )
}
