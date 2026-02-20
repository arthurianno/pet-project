import SwiftUI

struct ChartItemView: View {
    let weekdayText: String
    let barHeight: CGFloat
    let barColor: Color
    let animationDelay: Double
    let animateEntrance: Bool

    var body: some View {
        VStack(spacing: 5) {
            RoundedRectangle(cornerRadius: DS.Radius.xxs, style: .continuous)
                .fill(barColor)
                .frame(height: barHeight)
                .scaleEffect(y: animateEntrance ? 1 : 0.05, anchor: .bottom)
                .animation(
                    DS.Motion.emphasis.delay(animationDelay),
                    value: animateEntrance
                )

            Text(weekdayText)
                .font(.system(size: DS.Typography.miniChartWeekday, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .bottom)
    }
}
