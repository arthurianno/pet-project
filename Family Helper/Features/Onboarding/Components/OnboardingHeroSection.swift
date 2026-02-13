import SwiftUI

struct OnboardingHeroSection: View {
    var body: some View {
        VStack(spacing: DS.Spacing.md) {
            Image(systemName: "chart.line.uptrend.xyaxis.circle.fill")
                .font(.system(size: DS.Size.heroIcon, weight: .semibold))
                .foregroundStyle(.white)
                .padding(DS.Size.heroIconPadding)
                .background(
                    LinearGradient(
                        colors: [DSAtmosphere.Hero.gradientStart, DSAtmosphere.Hero.gradientEnd],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: Circle()
                )
                .shadow(
                    color: DSAtmosphere.Hero.shadowColor.opacity(DSAtmosphere.Hero.shadowOpacity),
                    radius: DSAtmosphere.Hero.shadowRadius,
                    x: 0,
                    y: DS.Spacing.sm
                )

            Text("Set your monthly budget")
                .font(.system(size: DS.Typography.heroTitle, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)

            Text("Plan together. Spend smarter.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, DS.Spacing.sm)
    }
}
