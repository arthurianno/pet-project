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
    
    let viewModel: HomeWeeklyMiniChartViewModel
    let animateEntrance: Bool
    let onOpenAdvancedChart: () -> Void
    
    var body: some View {
        HStack(alignment: .bottom, spacing: DS.Spacing.xs) {
            ForEach(viewModel.items) { item in
                ChartItemView(
                    weekdayText: item.weekdayText,
                    barHeight: item.barHeight,
                    barColor: viewModel.barFillColor(isDarkMode: colorScheme == .dark, hasSpend: item.hasSpend),
                    animationDelay: item.animationDelay,
                    animateEntrance: animateEntrance
                )
            }
        }
        .frame(height: DS.Size.miniChartHeight, alignment: .bottom)
        .contentShape(Rectangle())
        .onTapGesture(perform: onOpenAdvancedChart)
    }
}
