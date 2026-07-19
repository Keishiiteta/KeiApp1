//
//  EditIdeaView.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/03/28.
//

import SwiftUI

struct EditIdeaView: View {
    
    @State private var tag = ""
    @Binding var idea: Idea
    @Environment(\.dismiss) var dismiss
    
    @State private var editedTitle: String = ""
    @State private var editedContent: String = ""
    
    @ObservedObject var viewModel: IdeaViewModel
    
    let maxLength = 5000
    
    init(
        idea: Binding<Idea>,
        viewModel: IdeaViewModel
    ) {
        self._idea = idea
        self.viewModel = viewModel
        
        _editedTitle = State(wrappedValue: idea.wrappedValue.title)
        _editedContent = State(wrappedValue: idea.wrappedValue.content)
        _tag = State(wrappedValue: idea.wrappedValue.tag)
    }
    
    //フォーカス管理
    @FocusState private var focusedField: Field?
    
    enum Field {
        case title
        case content
        case tag
    }
    
    var body: some View {
        ZStack {
            Color(.white)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 8) {
                //タイトル入力
                VStack(alignment: .leading, spacing: 8) {
                    Text("タイトル")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    TextField("タイトル",text: $editedTitle)
                        .focused($focusedField, equals: .title)
                        .font(.title)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.05), radius: 5)
                }
                //内容入力
                VStack(alignment: .leading, spacing: 8) {
                    Text("内容")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    TextEditor(text: $editedContent)
                        .onChange(of: editedContent) {
                            if editedContent.count > maxLength {
                                editedContent = String(editedContent.prefix(maxLength))
                            }
                        }
                        .focused($focusedField, equals: .content)
                        .frame(minHeight: 150, maxHeight: 250)
                        .padding(8)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.05), radius: 5)
                }
                Text("残り \(maxLength - editedContent.count) 文字")
                    .font(.caption)
                    .foregroundColor(editedContent.count > 4500 ? .red: .gray)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                
                //                Picker("タグ", selection: $tag) {
                //                    ForEach(IdeaTag.allCases, id: \.self) { tag in
                //                        Text(tag.rawValue)
                //                    }
                //                }
                //                .pickerStyle(.segmented)
                
                TextField("タグ", text: $tag)
                    .focused($focusedField, equals: .tag)
                    .textFieldStyle(.roundedBorder)
                
                HStack {
                    Button("キャンセル") {
                        dismiss()
                    }
                    
                    Spacer()
                    
                    Button("保存") {
                        idea.title = editedTitle
                        idea.content = editedContent
                        idea.tag = tag
                        
                        viewModel.updateIdea(idea)
                        
                        dismiss()
                    }
                }
                .padding()
            }
            .onTapGesture {
                focusedField = nil
            }
            .padding()
            .background(Color(.systemGray6))
            .navigationTitle("編集")
        }
    }
}

#Preview {
    EditIdeaView(
        idea: .constant(
            Idea(
                title: "タイトル",
                content: "内容",
                tag: "学校"
            )
        ),
        viewModel: IdeaViewModel()
    )
}
