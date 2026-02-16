//
//  ChartView.swift
//  Family Helper
//
//  Created by Артур Шитиков on 13.02.26.
//

import Foundation
import SwiftUI

struct ChartView: View {
    @Environment(\.colorScheme) private var colorScheme
    
    let points: [HomeDailySpendPoint]
    let maxAmount: Double
    let animateEntrance: Bool
    let onOpenAdvancedChart: () -> Void
    
    var body: some View {
        HStack(alignment: .bottom, spacing: DS.Spacing.xs) {
            ForEach(Array(points.enumerated()), id: \.element.id) { index, point in
                VStack(spacing: 5) {
                    RoundedRectangle(cornerRadius: DS.Radius.xxs, style: .continuous)
                        .fill(
                            point.amount > 0
                            ? Color.accentColor.opacity(colorScheme == .dark ? 0.9 : 0.78)
                            : Color.secondary.opacity(colorScheme == .dark ? 0.24 : 0.14)
                        )
                        .frame(
                            height: max(
                                DS.Size.miniChartBarMinHeight,
                                (point.amount / maxAmount) * DS.Size.miniChartBarMaxHeight
                            )
                        )
                        .scaleEffect(y: animateEntrance ? 1 : 0.05, anchor: .bottom)
                        .animation(
                            DS.Motion.emphasis.delay(0.24 + Double(index) * 0.04),
                            value: animateEntrance
                        )
                    
                    Text(point.date.formatted(.dateTime.weekday(.narrow)))
                        .font(.system(size: DS.Typography.miniChartWeekday, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .bottom)
                
            }
        }
        .frame(height: DS.Size.miniChartHeight, alignment: .bottom)
        .contentShape(Rectangle())
        .onTapGesture(perform: onOpenAdvancedChart)
    }
}
