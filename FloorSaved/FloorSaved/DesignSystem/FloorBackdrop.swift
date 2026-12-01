import SwiftUI

enum FloorBackdrop {
    case launch
    case screen
    case sheet

    var image: ImageResource {
        switch self {
        case .launch: .launchBackground
        case .screen: .screenBackground
        case .sheet: .sheetBackground
        }
    }
}

extension View {
    func floorSheet() -> some View {
        floorBackdrop(.sheet)
            .presentationBackground(Color.backdrop)
            .presentationCornerRadius(36)
            .presentationDragIndicator(.hidden)
    }

    func floorBackdrop(_ backdrop: FloorBackdrop) -> some View {
        background {
            ZStack {
                Color.backdrop
                Image(backdrop.image)
                    .resizable()
                    .scaledToFill()
            }
            .ignoresSafeArea()
        }
    }
}
