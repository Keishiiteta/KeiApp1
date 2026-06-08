//
//  RatingView.swift
//  KeiApp1
//
//  Created by Tateishi Kei on 2026/04/21.
//

import SwiftUI

struct RatingView: View {
    @Binding var rating: Int
    var onUpdate: (() -> Void)?
    let maxRating = 4
    
    var body: some View {
        HStack {
            ForEach(0...maxRating, id: \.self) { number in
                Image(systemName: number < rating ? "star.fill" : "star")
                    .onTapGesture {
                        if rating == number + 1 {
                            rating = 0
                        } else {
                            rating = number + 1
                        }
                        
                        onUpdate?()
                    }
                    .foregroundColor(number <= rating ? .yellow : .gray)
            }
        }
    }
}

#Preview {
    RatingView(rating: .constant(2))
}
