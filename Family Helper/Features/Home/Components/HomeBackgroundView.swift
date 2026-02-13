import SwiftUI

struct HomeBackgroundView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()

            LinearGradient(
                colors: [
                    Color.accentColor.opacity(DSAtmosphere.Home.primaryOpacity(for: colorScheme)),
                    Color.cyan.opacity(DSAtmosphere.Home.secondaryOpacity(for: colorScheme)),
                    Color.clear
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.accentColor.opacity(DSAtmosphere.Home.primaryOpacity(for: colorScheme)))
                .frame(width: DSAtmosphere.Home.topGlowSize, height: DSAtmosphere.Home.topGlowSize)
                .blur(radius: DSAtmosphere.Home.topGlowBlur)
                .offset(x: DSAtmosphere.Home.topGlowOffset.width, y: DSAtmosphere.Home.topGlowOffset.height)

            Circle()
                .fill(Color.green.opacity(DSAtmosphere.Home.bottomGlowOpacity(for: colorScheme)))
                .frame(width: DSAtmosphere.Home.bottomGlowSize, height: DSAtmosphere.Home.bottomGlowSize)
                .blur(radius: DSAtmosphere.Home.bottomGlowBlur)
                .offset(x: DSAtmosphere.Home.bottomGlowOffset.width, y: DSAtmosphere.Home.bottomGlowOffset.height)
        }
    }
}
