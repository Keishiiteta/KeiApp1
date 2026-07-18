//
//  Idea.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/03/21.
//

import Foundation

struct Idea: Identifiable, Codable {
    var id = UUID().uuidString
    var title: String
    var content: String
    var rating: Int = 0
    var isFavorite: Bool = false
    var tag: String
    var createdAt: Date?
}

//enum IdeaTag: String, CaseIterable, Codable {
//    case 恋愛
//    case 学校
//    case バイト
//}
