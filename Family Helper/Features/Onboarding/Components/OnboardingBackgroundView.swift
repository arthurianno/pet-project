import SwiftUI

struct OnboardingBackgroundView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()

            LinearGradient(
                colors: [
                    Color.accentColor.opacity(DSAtmosphere.Onboarding.primaryOpacity(for: colorScheme)),
                    Color.mint.opacity(DSAtmosphere.Onboarding.secondaryOpacity(for: colorScheme)),
                    Color.clear
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.accentColor.opacity(DSAtmosphere.Onboarding.topGlowOpacity(for: colorScheme)))
                .frame(width: DSAtmosphere.Onboarding.topGlowSize, height: DSAtmosphere.Onboarding.topGlowSize)
                .blur(radius: DSAtmosphere.Onboarding.topGlowBlur)
                .offset(x: DSAtmosphere.Onboarding.topGlowOffset.width, y: DSAtmosphere.Onboarding.topGlowOffset.height)

            Circle()
                .fill(Color.teal.opacity(DSAtmosphere.Onboarding.bottomGlowOpacity(for: colorScheme)))
                .frame(width: DSAtmosphere.Onboarding.bottomGlowSize, height: DSAtmosphere.Onboarding.bottomGlowSize)
                .blur(radius: DSAtmosphere.Onboarding.bottomGlowBlur)
                .offset(x: DSAtmosphere.Onboarding.bottomGlowOffset.width, y: DSAtmosphere.Onboarding.bottomGlowOffset.height)
        }
    }
}
