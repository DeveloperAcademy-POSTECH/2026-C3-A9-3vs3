//
//  Definition.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct Definition: View {
    let index: Int
    let definition: String
    var body: some View {
        HStack(alignment: .center, spacing: 8){
            Text("\(index)")
                .pretendard(.medium, size: 18)
                .frame(height: 25)
                .foregroundStyle(Color("Gray#1"))
            Text(definition)
                .pretendard(.medium, size: 18)
                .frame(height: 25)
                .foregroundStyle(Color(.black))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
