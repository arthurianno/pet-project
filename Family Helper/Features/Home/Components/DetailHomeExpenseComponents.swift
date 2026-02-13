import SwiftUI

struct DetailExpenseHeaderCard: View {
    let viewModel: DetailHomeExpenseItemViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HStack(alignment: .top, spacing: DS.Spacing.md) {
                Circle()
                    .fill(viewModel.categoryColor.opacity(0.18))
                    .frame(width: 46, height: 46)
                    .overlay(
                        Image(systemName: viewModel.categoryIcon)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(viewModel.categoryColor)
                    )

                VStack(alignment: .leading, spacing: DS.Spacing.xxs) {
                    Text(viewModel.categoryTitleKey)
                        .font(.headline)
                    Text(viewModel.formattedDate)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if viewModel.isReceipt {
                    Image(systemName: "doc.text.viewfinder")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, DS.Spacing.sm)
                        .padding(.vertical, DS.Spacing.xs)
                        .background(Capsule().fill(Color.accentColor.opacity(0.12)))
                        .foregroundStyle(Color.accentColor)
                }
            }

            Text(viewModel.formattedExpenseAmount)
                .font(.system(size: 34, weight: .bold, design: .rounded))
        }
        .padding(DS.Spacing.section)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.xl, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.xl, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }
}

struct DetailExpenseMerchantSection: View {
    let viewModel: DetailHomeExpenseItemViewModel

    var body: some View {
        DetailExpenseSectionCard(title: "Purchase Place", icon: "mappin.and.ellipse") {
            VStack(alignment: .leading, spacing: DS.Spacing.md) {
                if let merchant = viewModel.merchant {
                    DetailExpenseInfoRow(icon: "building.2", title: "Merchant", value: merchant)
                }

                if let place = viewModel.place {
                    DetailExpenseInfoRow(icon: "storefront", title: "Place", value: place)
                }

                if let address = viewModel.address {
                    DetailExpenseInfoRow(icon: "location", title: "Address", value: address)
                }
            }
        }
    }
}

struct DetailExpenseProductsSection: View {
    let viewModel: DetailHomeExpenseItemViewModel

    var body: some View {
        DetailExpenseSectionCard(title: "Products", icon: "cart") {
            if viewModel.items.isEmpty {
                if viewModel.itemsCount > 0 {
                    Text("Items: \(viewModel.itemsCount)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("No product list in saved data.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            } else {
                VStack(spacing: DS.Spacing.md) {
                    ForEach(Array(viewModel.items.enumerated()), id: \.element.id) { index, item in
                        HStack(alignment: .top, spacing: DS.Spacing.md) {
                            Text(item.name)
                                .font(.subheadline)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            VStack(alignment: .trailing, spacing: DS.Spacing.xxs) {
                                Text(viewModel.formattedAmount(item.amount))
                                    .font(.subheadline.weight(.semibold))

                                if let vat = item.vat {
                                    Text("VAT \(viewModel.formattedAmount(vat))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, DS.Spacing.xs)

                        if index < viewModel.items.count - 1 {
                            Divider()
                        }
                    }
                }
            }
        }
    }
}

struct DetailExpenseTotalsSection: View {
    let viewModel: DetailHomeExpenseItemViewModel

    var body: some View {
        DetailExpenseSectionCard(title: "Totals", icon: "sum") {
            VStack(alignment: .leading, spacing: DS.Spacing.md) {
                HStack {
                    Text("Total")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(viewModel.formattedExpenseAmount)
                        .font(.subheadline.weight(.semibold))
                }

                if let vat = viewModel.vatTotal {
                    HStack {
                        Text("VAT total")
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(viewModel.formattedAmount(vat))
                            .font(.subheadline.weight(.semibold))
                    }
                }

                HStack {
                    Text("Items")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(viewModel.itemsCount)")
                        .font(.subheadline.weight(.semibold))
                }
            }
            .font(.subheadline)
        }
    }
}

struct DetailExpenseFiscalSection: View {
    let viewModel: DetailHomeExpenseItemViewModel

    var body: some View {
        DetailExpenseSectionCard(title: "Fiscal Data", icon: "number.square") {
            VStack(alignment: .leading, spacing: DS.Spacing.md) {
                if let fn = viewModel.fn {
                    DetailExpenseInfoRow(icon: "number", title: "FN", value: fn)
                }

                if let fd = viewModel.fd {
                    DetailExpenseInfoRow(icon: "number", title: "FD", value: fd)
                }

                if let fp = viewModel.fp {
                    DetailExpenseInfoRow(icon: "number", title: "FP", value: fp)
                }
            }
        }
    }
}

struct DetailExpenseNoteSection: View {
    let note: String

    var body: some View {
        DetailExpenseSectionCard(title: "Note", icon: "note.text") {
            Text(note)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct DetailExpenseSectionCard<Content: View>: View {
    let title: LocalizedStringKey
    let icon: String
    let content: Content

    init(title: LocalizedStringKey, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Label(title, systemImage: icon)
                .font(.headline)
            content
        }
        .padding(DS.Spacing.section)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .stroke(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }
}

struct DetailExpenseInfoRow: View {
    let icon: String
    let title: LocalizedStringKey
    let value: String

    var body: some View {
        HStack(alignment: .top, spacing: DS.Spacing.md) {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 16)

            Text(title)
                .foregroundStyle(.secondary)
                .frame(width: 72, alignment: .leading)

            Text(value)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.subheadline)
    }
}
