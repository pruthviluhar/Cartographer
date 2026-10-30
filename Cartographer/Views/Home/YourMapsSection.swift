//
//  YourMapsSection.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct YourMapsSection: View {

    let maps: [MapModel]

    var body: some View {

        VStack(
            alignment: .leading,
            spacing: 10
        ) {

            Text("Your Maps")
                .font(.system(
                    size: 15,
                    weight: .bold
                ))

            ForEach(maps) { map in

                MapListRow(map: map)
            }
        }
    }
}
