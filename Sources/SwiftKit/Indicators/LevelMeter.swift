import SwiftUI

/// An input level as a row of segments from the leading end: green, then yellow near the top,
/// red at clipping. For microphone and voice-over inputs in inspectors.
public struct LevelMeter: View {
    private let title: Text?
    private let level: Double
    private let peak: Double?

    /// A meter lit to `level` (0...1, already normalized from dB by the caller), with an
    /// optional held `peak` segment. `title` ("Microphone") names it for VoiceOver.
    public init(_ title: LocalizedStringKey? = nil, level: Double, peak: Double? = nil) {
        self.init(title: title.map { Text($0) }, level: level, peak: peak)
    }

    /// A meter named by a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, level: Double, peak: Double? = nil) {
        self.init(title: Text(title), level: level, peak: peak)
    }

    private init(title: Text?, level: Double, peak: Double?) {
        self.title = title
        self.level = ProgressValue.clamped(level)
        self.peak = peak.map(ProgressValue.clamped)
    }

    public var body: some View {
        Canvas { context, size in
            let count = IndicatorMetrics.levelMeterSegments
            let gap = IndicatorMetrics.levelMeterGap
            let width = (size.width - gap * CGFloat(count - 1)) / CGFloat(count)
            let lit = LevelMeterLayout.litSegments(level: level, segments: count)
            let peakIndex = peak.map { LevelMeterLayout.litSegments(level: $0, segments: count) - 1 }
            for index in 0..<count {
                let rect = CGRect(x: CGFloat(index) * (width + gap), y: 0, width: width, height: size.height)
                let shape = Path(roundedRect: rect, cornerRadius: Radius.forHeight(size.height))
                if index < lit || index == peakIndex {
                    context.fill(shape, with: .color(LevelMeterLayout.color(segment: index, of: count)))
                } else {
                    context.fill(shape, with: .style(FieldColors.track()))
                }
            }
        }
        .frame(height: IndicatorMetrics.levelMeterHeight)
        .flipsForRightToLeftLayoutDirection(true)
        .indicatorAccessibility(title, fallback: KitStrings.inputLevel, value: Text(ProgressValue.percent(level)))
    }
}

enum LevelMeterLayout {
    /// Segments lit for a level; a level just above silence lights the first.
    static func litSegments(level: Double, segments: Int) -> Int {
        let clamped = ProgressValue.clamped(level)
        guard clamped > 0 else { return 0 }
        return min(max(Int((Double(segments) * clamped).rounded(.up)), 1), segments)
    }

    /// Green to 75%, yellow to 90%, red above: where speech sits, where it's hot, where it clips.
    static func color(segment: Int, of segments: Int) -> Color {
        let position = Double(segment + 1) / Double(max(segments, 1))
        if position > 0.9 { return .red }
        if position > 0.75 { return .yellow }
        return .green
    }
}
