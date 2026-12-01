import SwiftUI

enum FloorFont {
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .custom("Unbounded-Black", size: size, relativeTo: style)
    }

    static func title(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        .custom("Unbounded-Bold", size: size, relativeTo: style)
    }

    static func heading(_ size: CGFloat, relativeTo style: Font.TextStyle = .headline) -> Font {
        .custom("Unbounded-SemiBold", size: size, relativeTo: style)
    }

    static func body(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom("Manrope-Medium", size: size, relativeTo: style)
    }

    static func regular(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom("Manrope-Regular", size: size, relativeTo: style)
    }

    static func emphasis(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom("Manrope-SemiBold", size: size, relativeTo: style)
    }

    static func strong(_ size: CGFloat, relativeTo style: Font.TextStyle = .callout) -> Font {
        .custom("Manrope-Bold", size: size, relativeTo: style)
    }
}
