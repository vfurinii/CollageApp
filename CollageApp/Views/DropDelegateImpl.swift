//
//  Untitled.swift
//  CollageApp
//
//  Created by Vitor Furini on 04/05/26.
//

import SwiftUI

struct DropDelegateImpl: DropDelegate {
    let item: CollageImage
    @Binding var items: [CollageImage]
    @Binding var dragged: CollageImage?

    func performDrop(info: DropInfo) -> Bool {
        return true
    }

    func dropEntered(info: DropInfo) {
        guard let dragged = dragged,
              dragged != item,
              let fromIndex = items.firstIndex(of: dragged),
              let toIndex = items.firstIndex(of: item)
        else { return }

        withAnimation {
            items.move(
                fromOffsets: IndexSet(integer: fromIndex),
                toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex
            )
        }
    }
}
