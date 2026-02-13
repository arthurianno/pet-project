import SwiftUI

struct AnimatedCurrencyText: View, Animatable {
    var value: Double
    let code: String

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text(CurrencyFormatterService.string(from: max(value, 0), code: code))
    }
}
