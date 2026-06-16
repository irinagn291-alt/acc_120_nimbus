import SwiftUI

enum AiryTypography {
    static let largeTitle = Font.system(size: 38, weight: .bold, design: .rounded)
    static let title1 = Font.system(size: 30, weight: .bold, design: .rounded)
    static let title2 = Font.system(size: 24, weight: .bold, design: .rounded)
    static let title3 = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let body = Font.system(size: 17, weight: .regular, design: .rounded)
    static let bodyMedium = Font.system(size: 17, weight: .semibold, design: .rounded)
    static let caption = Font.system(size: 12, weight: .medium, design: .rounded)
    static let captionMedium = Font.system(size: 13, weight: .bold, design: .rounded)
    static let metric = Font.system(size: 36, weight: .heavy, design: .rounded)
}

enum CloudSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 40
}

enum PillRadius {
    static let sm: CGFloat = 16
    static let md: CGFloat = 24
    static let lg: CGFloat = 32
    static let xl: CGFloat = 40
    static let pill: CGFloat = 999
}

enum CloudSize {
    static let minTouchTarget: CGFloat = 44
    static let cardMinHeight: CGFloat = 96
}

enum SoftGlyphs {
    static let today = "cloud.fill"
    static let workouts = "figure.strengthtraining.traditional"
    static let programs = "calendar.badge.clock"
    static let nutrition = "fork.knife"
    static let library = "books.vertical"
    static let calendar = "calendar.circle"
    static let analytics = "waveform.path.ecg"
    static let settings = "slider.horizontal.3"
    static let profile = "person.fill"
    static let goals = "flag.fill"
    static let body = "ruler"
    static let water = "drop.circle"
    static let calories = "bolt.circle.fill"
    static let protein = "p.square.fill"
    static let fat = "f.square.fill"
    static let carbs = "c.square.fill"
    static let search = "magnifyingglass.circle"
    static let add = "plus.circle.fill"
    static let edit = "square.and.pencil"
    static let delete = "xmark.bin.fill"
    static let export = "arrow.up.doc.fill"
    static let importIcon = "arrow.down.doc.fill"
    static let privacy = "hand.raised.fill"
    static let offline = "antenna.radiowaves.left.and.right.slash"
    static let error = "xmark.octagon.fill"
    static let success = "checkmark.seal.fill"
}
