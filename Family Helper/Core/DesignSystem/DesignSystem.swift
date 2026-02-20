import SwiftUI

enum DS {
    enum Typography {
        static let heroTitle: CGFloat = 30
        static let inputAmount: CGFloat = 28
        static let dailyAmount: CGFloat = 42
        static let categoryIcon: CGFloat = 14
        static let miniChartWeekday: CGFloat = 10
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 6
        static let sm: CGFloat = 8
        static let md: CGFloat = 10
        static let lg: CGFloat = 12
        static let xl: CGFloat = 14
        static let xxl: CGFloat = 16
        static let section: CGFloat = 20
    }

    enum Radius {
        static let xxs: CGFloat = 4
        static let sm: CGFloat = 10
        static let md: CGFloat = 14
        static let lg: CGFloat = 16
        static let xl: CGFloat = 22
        static let circle: CGFloat = 999
    }

    enum Size {
        static let categoryIconBubble: CGFloat = 36
        static let heroIcon: CGFloat = 46
        static let heroIconPadding: CGFloat = 16
        static let miniChartHeight: CGFloat = 64
        static let miniChartBarMaxHeight: CGFloat = 46
        static let miniChartBarMinHeight: CGFloat = 6

        static let scannerCornerRadius: CGFloat = 24
        static let scannerOverlayInset: CGFloat = 20
        static let scannerGuideCornerRadius: CGFloat = 16
        static let scannerGuideHeightRatio: CGFloat = 0.64
        static let scannerHeaderIcon: CGFloat = 24
    }

    enum Motion {
        static let entrance = Animation.spring(response: 0.55, dampingFraction: 0.88)
        static let emphasis = Animation.spring(response: 0.45, dampingFraction: 0.84)
        static let valueChange = Animation.easeOut(duration: 0.65)
        static let valueStrongChange = Animation.easeOut(duration: 0.75)
        static let progressChange = Animation.easeOut(duration: 0.7)
    }

    enum Opacity {
        static let textOnBackground: Double = 0.1
        static let cardStrokeLight: Double = 0.08
        static let cardStrokeDark: Double = 0.18
        static let cardShadowLight: Double = 0.05
        static let cardShadowDark: Double = 0.16
        static let disabled: Double = 0.55
    }

    enum Shadow {
        static let cardRadius: CGFloat = 14
        static let cardY: CGFloat = 10
        static let scannerRadius: CGFloat = 20
        static let scannerY: CGFloat = 12
    }
}

enum DSSurface {
    static func cardStrokeOpacity(for scheme: ColorScheme) -> Double {
        scheme == .dark ? DS.Opacity.cardStrokeDark : DS.Opacity.cardStrokeLight
    }

    static func cardShadowColor(for scheme: ColorScheme) -> Color {
        .black.opacity(scheme == .dark ? DS.Opacity.cardShadowDark : DS.Opacity.cardShadowLight)
    }
}

enum DSAtmosphere {
    enum Home {
        static let topGlowSize: CGFloat = 320
        static let bottomGlowSize: CGFloat = 280
        static let topGlowBlur: CGFloat = 78
        static let bottomGlowBlur: CGFloat = 76
        static let topGlowOffset = CGSize(width: -120, height: -280)
        static let bottomGlowOffset = CGSize(width: 150, height: 260)

        static func primaryOpacity(for scheme: ColorScheme) -> Double {
            scheme == .dark ? 0.2 : 0.1
        }

        static func secondaryOpacity(for scheme: ColorScheme) -> Double {
            scheme == .dark ? 0.12 : 0.06
        }

        static func bottomGlowOpacity(for scheme: ColorScheme) -> Double {
            scheme == .dark ? 0.14 : 0.07
        }
    }

    enum Onboarding {
        static let topGlowSize: CGFloat = 280
        static let bottomGlowSize: CGFloat = 260
        static let topGlowBlur: CGFloat = 72
        static let bottomGlowBlur: CGFloat = 68
        static let topGlowOffset = CGSize(width: -120, height: -240)
        static let bottomGlowOffset = CGSize(width: 140, height: 260)

        static func primaryOpacity(for scheme: ColorScheme) -> Double {
            scheme == .dark ? 0.22 : 0.12
        }

        static func secondaryOpacity(for scheme: ColorScheme) -> Double {
            scheme == .dark ? 0.18 : 0.09
        }

        static func topGlowOpacity(for scheme: ColorScheme) -> Double {
            scheme == .dark ? 0.2 : 0.1
        }

        static func bottomGlowOpacity(for scheme: ColorScheme) -> Double {
            scheme == .dark ? 0.14 : 0.08
        }
    }

    enum Hero {
        static let gradientStart = Color.accentColor
        static let gradientEnd = Color.mint
        static let shadowColor = Color.mint
        static let shadowOpacity: Double = 0.35
        static let shadowRadius: CGFloat = 12
    }
}
