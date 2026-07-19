//
//  AddIdeaView.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/03/21.
//

import SwiftUI

struct AddIdeaView: View {
    
    @State var tag = ""
    @ObservedObject var viewModel: IdeaViewModel
    @State var title = ""
    @State var content = ""
    private let maxLength = 5000
    
    //フォーカス管理
    @FocusState private var focusedField: Field?
    
    enum Field {
        case title
        case content
    }
    
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.white)
                    .ignoresSafeArea()
                
                VStack(alignment: .leading, spacing: 8) {
                    
                    //タイトル入力
                    VStack(alignment: .leading, spacing: 8) {
                        Text("タイトル")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        TextField("タイトルを入力", text: $title)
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
                        
                        TextEditor(text: $content)
                            .onChange(of: content) {
                                if content.count > maxLength {
                                    content = String(content.prefix(maxLength))
                                }
                            }
                            .focused($focusedField, equals: .content)
                            .frame(minHeight: 150, maxHeight: 250)
                            .padding(8)
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.05), radius: 5)
                    }
                    Text("残り \(maxLength - content.count) 文字")
                        .font(.caption)
                        .foregroundColor(content.count > 4500 ? .red: .gray)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    
                    //                    Picker("タグ", selection: $tag) {
                    //                        ForEach(IdeaTag.allCases, id: \.self) { tag in
                    //                            Text(tag.rawValue)
                    //                        }
                    //                    }
                    //                    .pickerStyle(.segmented)
                    TextField("タグを入力", text: $tag)
                        .textFieldStyle(.roundedBorder)
                    
                    //保存ボタン
                    Button(action: {
                        //入力チェック
                        guard !title.isEmpty, !content.isEmpty else {
                            print("未入力あり")
                            return
                        }
                        
                        viewModel.addIdea(title: title, content: content, tag: tag)
                        
                        title = ""
                        content = ""
                        tag = ""
                        focusedField = nil
                        print("保存 tapped")
                    }) {
                        Text("保存")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(title.isEmpty || content.isEmpty ? Color.gray : Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                }
                .onTapGesture {
                    focusedField = nil
                }
                .padding()
                .background(Color(.systemGray6))
                .navigationTitle("ネタ追加")
            }
        }
    }
}

#Preview {
    AddIdeaView(viewModel: IdeaViewModel())
}
