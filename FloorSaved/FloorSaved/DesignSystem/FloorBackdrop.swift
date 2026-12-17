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

private struct BayTightKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var bayTight: Bool {
        get { self[BayTightKey.self] }
        set { self[BayTightKey.self] = newValue }
    }
}

struct BayMeasure: ViewModifier {
    func body(content: Content) -> some View {
        GeometryReader { proxy in
            content
                .environment(\.bayTight, proxy.size.height > 0 && proxy.size.height < 740)
                .frame(width: proxy.size.width, height: proxy.size.height)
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
