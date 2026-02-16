//
//  HomeExpensesCard.swift
//  Family Helper
//
//  Created by Артур Шитиков on 12.02.26.
//

import Foundation
import SwiftUI

struct HomeExpensesCard: View {
    
    var expense: Expense
    var isScannedReceipt: (Expense) -> Bool
    var trimmed: (String?) -> String?
    var currencyCode: String
    
    var body: some View {
        HStack(spacing: DS.Spacing.lg) {
            Circle()
                .fill(HomeCategoryStyle.color(for: expense.category).opacity(0.18))
                .frame(width: DS.Size.categoryIconBubble, height: DS.Size.categoryIconBubble)
                .overlay(
                    Image(systemName: HomeCategoryStyle.icon(for: expense.category))
                        .font(.system(size: DS.Typography.categoryIcon, weight: .semibold))
                        .foregroundStyle(HomeCategoryStyle.color(for: expense.category))
                )
            
            VStack(alignment: .leading, spacing: DS.Spacing.xxs) {
                HStack(spacing: DS.Spacing.xs) {
                    Text(HomeCategoryStyle.titleKey(for: expense.category))
                        .font(.headline)
                    
                    if isScannedReceipt(expense) {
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
                
                if let note = trimmed(expense.note) {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                
                Text(expense.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer(minLength: DS.Spacing.sm)
            
            VStack(alignment: .trailing, spacing: DS.Spacing.xxs) {
                Text(CurrencyFormatterService.string(from: expense.amount, code: currencyCode))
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


    
#Preview {
    ({
        let calendar = Calendar.current
        let now = Date()
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now

        let settings = BudgetSettings(
            monthlyBudget: 1200,
            currencyCode: "EUR",
            monthStart: monthStart
        )

        let expenses: Expense =
            Expense(amount: 4.90,  date: calendar.date(byAdding: .hour, value: -2,  to: now)!, category: "Food",      note: "Coffee")

        // Если тебе нужен summary — оставь, но тут он не используется
        // let summary = BudgetSummary.make(settings: settings, expenses: expenses, now: now, calendar: calendar)

        return HomeExpensesCard(
            expense: expenses,
            isScannedReceipt: { e in
                e.note?.lowercased().contains("scanned receipt") ?? false
            },
            trimmed: { note in
                guard let note else { return nil }
                let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
                return trimmed.isEmpty ? nil : trimmed
            },
            currencyCode: settings.currencyCode
        )
    })()
}
