//
//  IdeaViewModel.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/03/21.
//

import Foundation
import SwiftUI
import Combine
import FirebaseFirestore
import FirebaseAuth

class IdeaViewModel: ObservableObject {
    
    //保存データ
    @Published var ideas: [Idea] = [] {
        didSet {
            saveIdeas()
        }
    }
    
    //ゴミ箱データ
    @Published var trashIdeas: [Idea] = [] {
        didSet {
            saveIdeas()
        }
    }
    
    //並び替え
    @Published var isSortedByRating = false
    
    //保存キー
    private let key = "ideas_key"
    private let trashKey = "trash_ideas_key"
    
    //初期化(アプリ起動時に読み込む)
    init() {
        fetchIdeas()
        
        if let trashData = UserDefaults.standard.data(forKey: trashKey),
           let decodedTrash = try? JSONDecoder().decode([Idea].self, from: trashData) {
            trashIdeas = decodedTrash
        }
    }
    
    //    //読み込み fetchIdeas()に移行
    //    func loadIdeas() {
    //        db.collection("users")
    //            .document(userId)
    //            .collection("ideas")
    //            .getDocuments { snapshot, error in
    //            if let error = error {
    //                print("読み込み失敗: \(error)")
    //                return
    //            }
    //
    //            guard let documents = snapshot?.documents else {
    //                return
    //            }
    //
    //            //Firestore空ならサンプル表示
    //            if documents.isEmpty {
    //                self.ideas = [
    //                    Idea(
    //                        title: "サンプルタイトル",
    //                        content: "ここにネタを書こう",
    //                        tag: "学校"
    //                    ),
    //                    Idea(
    //                        title: "恋愛ネタ",
    //                        content: "好きな人との出来事",
    //                        tag: "恋愛"
    //                    )
    //                ]
    //                return
    //            }
    //
    //            self.ideas = documents.compactMap { document in
    //                let data = document.data()
    //
    //                return Idea(
    //                    id: data["id"] as? String ?? "",
    //                    title: data["title"] as? String ?? "",
    //                    content: data["content"] as? String ?? "",
    //                    rating: data["rating"] as? Int ?? 0,
    //                    isFavorite: data["isFavorite"] as? Bool ?? false,
    //                    tag: data["tag"] as? String ?? ""
    //                )
    //            }
    //        }
    ////        if let data = UserDefaults.standard.data(forKey: key),
    ////           let decoded = try? JSONDecoder().decode([Idea].self, from: data), !decoded.isEmpty {
    ////            ideas = decoded
    ////        } else {
    ////            ideas = [
    ////                Idea(title: "タイトル", content: "内容1", tag: "学校"),
    ////                Idea(title: "タイトル2", content: "内容2", tag: "恋愛")
    ////            ]
    ////        }
    ////        if let trashData = UserDefaults.standard.data(forKey: trashKey),
    ////           let decodedTrash = try? JSONDecoder().decode([Idea].self, from: trashData) {
    ////            trashIdeas = decodedTrash
    ////        }
    //    }
    
    //保存
    func saveIdeas() {
        if let data = try? JSONEncoder().encode(ideas) {
            UserDefaults.standard.set(data, forKey: key)
        }
        if let encodedTrash = try? JSONEncoder().encode(trashIdeas) {
            UserDefaults.standard.set(encodedTrash, forKey: trashKey)
        }
    }
    
    //追加
    func addIdea(title: String, content: String, tag: String) {
        print("保存先userId =", userId)
        let docRef = db.collection("users")
            .document(userId)
            .collection("ideas")
            .document()
        
        let newIdea = Idea(
            id: docRef.documentID,
            title: title,
            content: content,
            rating: 0,
            isFavorite: false,
            tag: tag,
            createdAt: Date()
        )
        ideas.insert(newIdea, at:0)
        
        let data: [String: Any] = [
            "title": newIdea.title,
            "content": newIdea.content,
            "rating": newIdea.rating,
            "isFavorite": newIdea.isFavorite,
            "tag": newIdea.tag,
            "createdAt": FieldValue.serverTimestamp()
        ]
        
        docRef.setData(data) { error in
            if let error = error {
                print("Firestoreへの保存失敗: \(error)")
                
                DispatchQueue.main.async {
                    self.ideas.removeAll { idea in
                        idea.id == newIdea.id
                    }
                }
                return
            } else {
                print("Firestoreへの保存成功")
            }
        }
    }
    
    
    //    //削除
    //    func deleteIdea(at offsets: IndexSet) {
    //        for index in offsets {
    //            let idea = ideas[index]
    //            //ゴミ箱へ追加
    //            trashIdeas.append(idea)
    //            //ローカルから削除
    //            ideas.remove(at: index)
    //
    //            //Firestoreから削除
    //            db.collection("users")
    //                .document(userId)
    //                .collection("ideas")
    //                .document(idea.id)
    //                .delete { error in
    //                    if let error = error {
    //                        print("削除失敗: \(error)")
    //                    } else {
    //                        print("Firestore削除成功")
    //                    }
    //                }
    //        }
    //    }
    
    //削除
    func deleteIdea(_ idea: Idea) {
        guard let index = ideas.firstIndex(
            where: { $0.id == idea.id}
        ) else {
            return
        }
        
        //ゴミ箱へ追加
        trashIdeas.append(idea)
        
        //一覧から削除
        ideas.remove(at: index)
        
        //Firestoreから削除
        db.collection("users")
            .document(userId)
            .collection("ideas")
            .document(idea.id)
            .delete { error in
                if let error = error {
                    print("削除失敗: \(error)")
                } else {
                    print("Firestore削除成功")
                }
            }
    }
    
    //ゴミ箱から１件完全削除
    func deleteTrashIdea(at offsets: IndexSet) {
        trashIdeas.remove(atOffsets: offsets)
    }
    
    //ゴミ箱を全削除
    func deleteAllTrashIdeas() {
        trashIdeas.removeAll()
    }
    
    //復元
    func restoreIdea(at offsets: IndexSet) {
        for index in offsets {
            let idea = trashIdeas[index]
            ideas.insert(idea, at: 0)
            let docRef = db.collection("users")
                .document(userId)
                .collection("ideas")
                .document(idea.id)
            
            docRef.setData([
                "id": idea.id,
                "title": idea.title,
                "content": idea.content,
                "tag": idea.tag,
                "rating": idea.rating,
                "isFavorite": idea.isFavorite,
                "createdAt": idea.createdAt ?? Date()
            ]) { error in
                if let error = error {
                    print("復元失敗: \(error)")
                } else {
                    print("復元成功")
                }
            }
        }
        trashIdeas.remove(atOffsets: offsets)
    }
    
    //並び替え
    func toggleSort() {
        isSortedByRating.toggle()
        
        if isSortedByRating {
            ideas.sort { $0.rating > $1.rating }
        } else {
            ideas.sort {
                ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast)
            }
        }
    }
    
    //Firebase
    let db = Firestore.firestore()
    var userId: String {
        Auth.auth().currentUser?.uid ?? "unknown"
    }
    
    //Firebase(サンプルデータ,ロード)
    func fetchIdeas() {
        print("userId =", userId)
        db.collection("users")
            .document(userId)
            .collection("ideas")
        //作成日時が新しい順に取得
            .order(by: "createdAt", descending: true)
        
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("Firestore読み込み失敗: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("Firestoreのデータを取得できませんでした")
                    return
                }
                
                let fetchedIdeas = documents.compactMap { document -> Idea? in
                    let data = document.data()
                    
                    //FirestoreのTimestampをSwiftのDateに変換
                    let createdAt = (
                        data["createdAt"] as? Timestamp
                    )?.dateValue()
                    
                    return Idea(
                        //データ内のidではなく、Firestoreの文書IDを使用
                        id: document.documentID,
                        title: data["title"] as? String ?? "",
                        content: data["content"] as? String ?? "",
                        rating: data["rating"] as? Int ?? 0,
                        isFavorite: data["isFavorite"] as? Bool ?? false,
                        tag: data["tag"] as? String ?? "",
                        createdAt: createdAt
                    )
                }
                
                DispatchQueue.main.async {
                    self.ideas = fetchedIdeas
                }
            }
    }
    
    //編集
    func updateIdea(_ idea: Idea) {
        db.collection("users")
            .document(userId)
            .collection("ideas")
            .document(idea.id)
            .updateData([
                "id": idea.id,
                "title": idea.title,
                "content": idea.content,
                "tag": idea.tag,
                "rating": idea.rating,
                "isFavorite": idea.isFavorite
            ]) { error in
                if let error = error {
                    print("更新失敗: \(error)")
                } else {
                    print("更新成功")
                }
            }
    }
}
