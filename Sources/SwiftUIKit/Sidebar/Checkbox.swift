import SwiftUI

/// The one check for items: a circle tinted with the item's color, filled with a check when done.
/// Items counted several times a day fill a ring around the same circle, a step per count, and
/// show the check once reached. Its size follows `controlSize`; the frame is the circle, and its
/// hit area grows to ``HitArea/minimum`` without moving
/// anything around it.
public struct Checkbox: View {
    enum Mark: Equatable {
        case toggle(isDone: Bool)
        case count(Int, target: Int)

        var isDone: Bool {
            switch self {
            case let .toggle(isDone): isDone
            case let .count(count, target): count >= max(target, 1)
            }
        }
    }

    private let label: Text
    private let mark: Mark
    private let tint: Color?
    private let action: () -> Void
    private let onDecrement: (() -> Void)?

    @Environment(\.controlSize) private var controlSize

    /// A check for the item called `title` (read by VoiceOver, not shown), filled when `isDone`.
    /// `tint` is the item's color; nil follows the environment's `.tint`.
    public init(_ title: LocalizedStringKey, tint: Color? = nil, isDone: Bool, action: @escaping () -> Void) {
        self.init(label: Text(title), tint: tint, mark: .toggle(isDone: isDone), action: action, onDecrement: nil)
    }

    /// A check for an item named by a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, tint: Color? = nil, isDone: Bool, action: @escaping () -> Void) {
        self.init(label: Text(title), tint: tint, mark: .toggle(isDone: isDone), action: action, onDecrement: nil)
    }

    /// A counted check for the item called `title`: a ring filled `count` of `target` steps,
    /// checked once reached. `action` adds one; `onDecrement`, when given, removes one from the
    /// context menu ("Remove One") and VoiceOver's adjust gesture.
    public init(
        _ title: LocalizedStringKey,
        tint: Color? = nil,
        count: Int,
        of target: Int,
        action: @escaping () -> Void,
        onDecrement: (() -> Void)? = nil
    ) {
        self.init(label: Text(title), tint: tint, mark: .count(count, target: target), action: action, onDecrement: onDecrement)
    }

    /// A counted check for an item named by a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        tint: Color? = nil,
        count: Int,
        of target: Int,
        action: @escaping () -> Void,
        onDecrement: (() -> Void)? = nil
    ) {
        self.init(label: Text(title), tint: tint, mark: .count(count, target: target), action: action, onDecrement: onDecrement)
    }

    init(label: Text, tint: Color?, mark: Mark, action: @escaping () -> Void, onDecrement: (() -> Void)?) {
        self.label = label
        self.mark = mark
        self.tint = tint
        self.action = action
        self.onDecrement = onDecrement
    }

    public var body: some View {
        let diameter = SidebarMetrics.checkboxDiameter(controlSize)
        let outset = max(HitArea.minimum - diameter, 0) / 2
        Button(action: action) {
            CheckboxMark(mark: mark, tint: tint, diameter: diameter)
                .frame(width: diameter, height: diameter)
                .contentShape(Rectangle().inset(by: -outset))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .modifier(CheckboxAccessibility(mark: mark, action: action, onDecrement: onDecrement))
    }
}

/// The circle, ring and check, animated once here rather than by every row that holds one.
private struct CheckboxMark: View {
    let mark: Checkbox.Mark
    let tint: Color?
    let diameter: CGFloat

    var body: some View {
        ZStack {
            if mark.isDone {
                Circle().fill(tint.resolvedStyle)
                CheckmarkShape()
                    .stroke(style: StrokeStyle(lineWidth: diameter * SidebarMetrics.checkmarkLineWidthRatio, lineCap: .round, lineJoin: .round))
                    .glyphStyle(onFill: tint)
                    .padding(diameter * SidebarMetrics.checkmarkInsetRatio)
                    .transition(.scale.combined(with: .opacity))
            } else {
                Circle().strokeBorder(.secondary, lineWidth: Stroke.checkbox)
                if case let .count(count, target) = mark, count > 0 {
                    let arc = diameter * SidebarMetrics.countArcRatio
                    Circle()
                        .inset(by: arc / 2)
                        .trim(from: 0, to: Double(count) / Double(max(target, 1)))
                        .stroke(tint.resolvedStyle, style: StrokeStyle(lineWidth: arc, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
            }
        }
        .animation(.interface, value: mark)
        // A check and a clockwise ring read the same in every language: never mirrored.
        .environment(\.layoutDirection, .leftToRight)
    }
}

private struct CheckboxAccessibility: ViewModifier {
    let mark: Checkbox.Mark
    let action: () -> Void
    let onDecrement: (() -> Void)?

    func body(content: Content) -> some View {
        switch mark {
        case let .toggle(isDone):
            content
                .accessibilityValue(Text(isDone ? KitStrings.done : KitStrings.notDone))
                .accessibilityAddTraits(.isToggle)
        case let .count(count, target):
            let counted = content
                .accessibilityValue(Text("\(count) of \(target)"))
                .accessibilityAddTraits(.isButton)
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: action()
                    case .decrement: onDecrement?()
                    @unknown default: break
                    }
                }
            if let onDecrement {
                counted.contextMenu {
                    Button(action: onDecrement) {
                        Label { Text(KitStrings.removeOne) } icon: { Image(systemName: "minus") }
                    }
                    .disabled(count <= 0)
                }
            } else {
                counted
            }
        }
    }
}

/// A check mark drawn as a path, so it scales with the circle instead of a font size.
struct CheckmarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.55))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.38, y: rect.maxY - rect.height * 0.08))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.1))
        return path
    }
}
