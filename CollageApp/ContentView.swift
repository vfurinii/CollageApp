//
//  ContentView.swift
//  CollageApp
//
//  Created by Vitor Furini on 04/05/26.
//

import SwiftUI

struct ContentView: View {
    @State private var images: [CollageImage] = []
    @State private var selected: Set<UUID> = []
    @State private var zoom: CGFloat = 1.0
    @State private var spacing: CGFloat = 8

    var body: some View {
        VStack {
            ToolbarView(
                images: $images,
                zoom: $zoom,
                spacing: $spacing
            )

            GridView(
                images: $images,
                selected: $selected,
                zoom: $zoom,
                spacing: $spacing
            )
        }
        .frame(minWidth: 800, minHeight: 600)
    }
}
