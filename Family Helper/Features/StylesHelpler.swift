//
//  StylesHelpler.swift
//  Family Helper
//
//  Created by Артур Шитиков on 23.02.2026.
//

import Foundation
import SwiftUI

extension View {
    func cardStyle() -> some View {
        self.modifier(CardStyle())
    }
    func entranceAnimation(isVisible: Bool, delay: Double, yOffset: CGFloat, scale: CGFloat? = 1) -> some View {
        self.modifier(EntranceAnimationModifier(isVisible: isVisible, delay: delay, yOffset: yOffset, scale: scale ?? 1))
    }
    func listRowSettings(top: CGFloat, leading: CGFloat, bottom: CGFloat, trailling: CGFloat) -> some View {
        self.modifier(ListRowSettings(top: top, leading: leading, bottom: bottom, trailing: trailling))
    }
}

private struct CardStyle : ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                    .strokeBorder(.primary.opacity(DSSurface.cardStrokeOpacity(for: colorScheme)), lineWidth: 1)
            )
            .shadow(color: DSSurface.cardShadowColor(for: colorScheme), radius: DS.Shadow.cardRadius, x: 0, y: DS.Shadow.cardY)
    }
}

private struct ListRowSettings : ViewModifier {
    let top: CGFloat
    let leading: CGFloat
    let bottom: CGFloat
    let trailing: CGFloat
    
    func body(content: Content) -> some View {
        content
            .listRowInsets(
                EdgeInsets(
                    top: top,
                    leading: leading,
                    bottom: bottom,
                    trailing: trailing
                )
            )
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }
}


private struct EntranceAnimationModifier: ViewModifier {
    let isVisible: Bool
    let delay: Double
    let yOffset: CGFloat
    var scale: CGFloat = 1

    func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0)
            .offset(y: isVisible ? 0 : yOffset)
            .scaleEffect(isVisible ? 1 : scale)
            .animation(DS.Motion.entrance.delay(delay), value: isVisible)
    }
}
