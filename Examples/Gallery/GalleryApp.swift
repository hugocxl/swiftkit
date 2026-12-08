import AppKit
import SwiftUI
import SwiftUIKit

/// The gallery: every element and composition of SwiftUIKit, to judge them by eye.
///
/// Arguments (for scripts and agents):
///   --entry <id>          select an entry in the catalog
///   --composition <id>    open only that composition's window
///   --appearance light|dark
///   --list                print every entry id and its kind, then quit
///   --window-size WxH     resize windows once open (points)
///   --column-width <pt>   width specimens are drawn at (catalog)
///   --window-id-file <f>  once settled, write the front window's number to <f> (scripts/snapshot.sh)
@main
struct GalleryApp: App {
    @NSApplicationDelegateAdaptor(GalleryAppDelegate.self) private var delegate

    var body: some Scene {
        Window("SwiftUI Kit Gallery", id: "catalog") {
            CatalogView(initialEntry: LaunchOptions.current.entry)
                .modifier(AppearanceModifier())
        }
        .defaultSize(width: 1100, height: 760)

        WindowGroup("Composition", for: String.self) { $id in
            if let id, let window = Catalog.entry(id)?.window {
                window().modifier(AppearanceModifier())
            }
        }
        .defaultSize(width: 1200, height: 780)
    }
}

struct LaunchOptions {
    var entry: String?
    var composition: String?
    var appearance: String?
    var windowIDFile: String?
    var windowSize: CGSize?
    var columnWidth: CGFloat?

    static let current: LaunchOptions = {
        var options = LaunchOptions()
        let args = CommandLine.arguments
        func value(_ flag: String) -> String? {
            guard let i = args.firstIndex(of: flag), i + 1 < args.count else { return nil }
            return args[i + 1]
        }
        options.entry = value("--entry")
        options.composition = value("--composition")
        options.appearance = value("--appearance")
        options.windowIDFile = value("--window-id-file")
        if let size = value("--window-size")?.split(separator: "x").compactMap({ Double($0) }), size.count == 2 {
            options.windowSize = CGSize(width: size[0], height: size[1])
        }
        options.columnWidth = value("--column-width").flatMap(Double.init).map { CGFloat($0) }
        return options
    }()
}

/// Appearance chosen in the toolbar, or by `--appearance`.
@MainActor @Observable
final class GallerySettings {
    static let shared = GallerySettings()
    var colorScheme: ColorScheme? = {
        switch LaunchOptions.current.appearance {
        case "dark": .dark
        case "light": .light
        default: nil
        }
    }()
}

struct AppearanceModifier: ViewModifier {
    @State private var settings = GallerySettings.shared
    @ViewBuilder func body(content: Content) -> some View {
        // Only when one is chosen, so a composition's own default (Filmatte is dark) holds.
        if let scheme = settings.colorScheme {
            content.preferredColorScheme(scheme)
        } else {
            content
        }
    }
}

@MainActor
final class GalleryAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        if CommandLine.arguments.contains("--list") {
            // One entry per line, "<id> <element|composition>", for scripts/snapshot-all.sh.
            for entry in Catalog.entries {
                print(entry.id, entry.window == nil ? "element" : "composition")
            }
            exit(0)
        }
        NSApp.setActivationPolicy(.regular)
        NSApp.activate()
        let options = LaunchOptions.current
        if let composition = options.composition {
            // Open the composition window, then close the catalog so the snapshot is unambiguous.
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(300))
                OpenWindowBridge.open?(composition)
                try? await Task.sleep(for: .milliseconds(300))
                NSApp.windows.first { $0.identifier?.rawValue == "catalog" }?.close()
            }
        }
        if let size = options.windowSize {
            // Restored frames would otherwise win over defaultSize; scripts need a known size.
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(800))
                for window in NSApp.windows where window.isVisible {
                    var frame = window.frame
                    frame.origin.y += frame.height - size.height
                    frame.size = size
                    window.setFrame(frame, display: true)
                }
            }
        }
        if let path = options.windowIDFile {
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(2))
                let window = NSApp.orderedWindows.first { $0.isVisible && $0.contentView != nil }
                try? "\(window?.windowNumber ?? 0)".write(toFile: path, atomically: true, encoding: .utf8)
            }
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

/// Lets the delegate open a composition window through SwiftUI's `openWindow`.
@MainActor
enum OpenWindowBridge {
    static var open: ((String) -> Void)?
}
