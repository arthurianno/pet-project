//
//  HomeExpensesCard.swift
//  Family Helper
//
//  Created by Артур Шитиков on 12.02.26.
//

import Foundation
import SwiftUI

struct HomeExpensesCard: View {
    let viewModel: HomeExpensesListViewModel.Row

    var body: some View {
        HStack(spacing: DS.Spacing.lg) {
            Circle()
                .fill(viewModel.categoryColor.opacity(0.18))
                .frame(width: DS.Size.categoryIconBubble, height: DS.Size.categoryIconBubble)
                .overlay(
                    Image(systemName: viewModel.categoryIcon)
                        .font(.system(size: DS.Typography.categoryIcon, weight: .semibold))
                        .foregroundStyle(viewModel.categoryColor)
                )
            
            VStack(alignment: .leading, spacing: DS.Spacing.xxs) {
                HStack(spacing: DS.Spacing.xs) {
                    Text(viewModel.categoryTitleKey)
                        .font(.headline)
                    
                    if viewModel.isScannedReceipt {
                        Image(systemName: "doc.text.viewfinder")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, DS.Spacing.xs)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(Color.accentColor.opacity(0.12))
                            )
                            .foregroundStyle(Color.accentColor)
                    }
                }
                
                if let note = viewModel.note {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                
                Text(viewModel.dateText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer(minLength: DS.Spacing.sm)
            
            VStack(alignment: .trailing, spacing: DS.Spacing.xxs) {
                Text(viewModel.amountText)
                    .font(.headline.weight(.semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, DS.Spacing.xs)
    }
}
