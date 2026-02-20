//
//  CurrencyFormatterService.swift
//  Family Helper
//
//  Created by Arthur on 11.02.26.
//

import Foundation

enum CurrencyFormatterService {
    static func string(from value: Double, code: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}
