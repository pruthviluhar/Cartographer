//
//  MapThumbnail.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct MapThumbnail: View {

    let imageName: String
    let size: CGSize

    init(
        imageName: String,
        width: CGFloat = 70,
        height: CGFloat = 55
    ) {
        self.imageName = imageName
        self.size = CGSize(
            width: width,
            height: height
        )
    }

    var body: some View {

        Image(imageName)
            .resizable()
            .scaledToFill()
            .frame(
                width: size.width,
                height: size.height
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 12,
                    style: .continuous
                )
            )
    }
}
