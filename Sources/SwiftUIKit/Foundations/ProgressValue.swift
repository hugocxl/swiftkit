import Foundation

/// Clamping and formatting shared by every progress mark, so bars, rings, gauges, meters and the
/// percent figures in rows agree on what a value means.
enum ProgressValue {
    /// `value` clamped to 0...1. NaN, a common result of 0/0, reads as no progress.
    static func clamped(_ value: Double) -> Double {
        guard value.isFinite else { return value == .infinity ? 1 : 0 }
        return min(max(value, 0), 1)
    }

    /// "62%" for 0.62, rounded to a whole percent, after clamping.
    static func percent(_ value: Double, locale: Locale = .autoupdatingCurrent) -> String {
        clamped(value).formatted(.percent.precision(.fractionLength(0)).locale(locale))
    }
}
