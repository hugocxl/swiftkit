import Foundation

/// Formats and parses a number with an optional unit ("12 px", "38%", "1.5×", "45°"), so
/// `TextField(value:format:)` round-trips what people type with or without the unit.
///
/// `scale` maps stored to shown values: a 0…1 opacity shown as 0…100 % has `scale: 100`.
public struct UnitValueFormatStyle: ParseableFormatStyle, Sendable {
    /// The unit after the number. Symbols (%, °, ×) attach to it; words get a space.
    public var unit: String
    /// Digits after the decimal separator.
    public var fractionDigits: Int
    /// Stored value × scale = shown value.
    public var scale: Double
    /// The locale the number is written in.
    public var locale: Locale

    /// A format with an optional unit, decimals and scale.
    public init(
        unit: String = "", fractionDigits: Int = 0, scale: Double = 1,
        locale: Locale = .autoupdatingCurrent
    ) {
        self.unit = unit
        self.fractionDigits = fractionDigits
        self.scale = scale
        self.locale = locale
    }

    /// Reads typed text back into a stored value.
    public var parseStrategy: Strategy { Strategy(scale: scale) }

    /// The value as shown, in the units people read.
    public func format(_ value: Double) -> String {
        var shown = value * scale
        // "-0" reads as a mistake; a value that rounds to zero is zero.
        let precision = pow(10, Double(max(fractionDigits, 0)))
        if (shown * precision).rounded() == 0 { shown = 0 }
        let number = shown.formatted(
            .number.precision(.fractionLength(max(fractionDigits, 0))).grouping(.never)
                .locale(locale))
        if unit.isEmpty { return number }
        return Self.attachedUnits.contains(unit) ? number + unit : "\(number) \(unit)"
    }

    /// The smallest change the format shows, in stored units: one step of the last digit
    /// shown ("38.2%" at `scale: 100` is 0.001). Number and slider fields step by it unless
    /// given a step.
    public var increment: Double {
        let shown = pow(10, -Double(max(fractionDigits, 0)))
        return scale == 0 || !scale.isFinite ? shown : shown / abs(scale)
    }

    /// The number alone, without its unit, for a field too narrow for both.
    func formatWithoutUnit(_ value: Double) -> String {
        var copy = self
        copy.unit = ""
        return copy.format(value)
    }

    /// The same format in another locale.
    public func locale(_ locale: Locale) -> UnitValueFormatStyle {
        var copy = self
        copy.locale = locale
        return copy
    }

    /// Units written against the number, as people write them.
    static let attachedUnits: Set<String> = ["%", "°", "×", "x", ":1"]

    /// Reads a number typed with or without its unit, with a point or a comma as the decimal
    /// separator and a typographic minus, and returns the stored value.
    public struct Strategy: ParseStrategy, Sendable {
        /// The format's scale, divided back out of the typed number.
        public var scale: Double

        /// A strategy that divides typed numbers by `scale`.
        public init(scale: Double) {
            self.scale = scale
        }

        public func parse(_ value: String) throws -> Double {
            let numeric = value
                .replacingOccurrences(of: "\u{2212}", with: "-")
                .filter { $0.isASCII && ($0.isNumber || $0 == "-" || $0 == "." || $0 == ",") }
                .replacingOccurrences(of: ",", with: ".")
            guard let number = Double(numeric), number.isFinite else {
                throw CocoaError(.formatting)
            }
            return scale == 0 ? number : number / scale
        }
    }
}

extension FormatStyle where Self == UnitValueFormatStyle {
    /// A number with an optional unit: `.value(unit: "px")`, `.value(unit: "%", scale: 100)`,
    /// `.value(unit: "×", fractionDigits: 1)`.
    public static func value(unit: String = "", fractionDigits: Int = 0, scale: Double = 1)
        -> UnitValueFormatStyle
    {
        UnitValueFormatStyle(unit: unit, fractionDigits: fractionDigits, scale: scale)
    }
}
