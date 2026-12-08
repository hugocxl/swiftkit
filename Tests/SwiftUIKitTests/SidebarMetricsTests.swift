import SwiftUI
import Testing
@testable import SwiftUIKit

struct SidebarMetricsTests {
    @Test func checkboxGrowsWithControlSize() {
        let sizes: [ControlSize] = [.mini, .small, .regular, .large, .extraLarge]
        let diameters = sizes.map { SidebarMetrics.checkboxDiameter($0) }
        #expect(diameters == diameters.sorted())
        #expect(SidebarMetrics.checkboxDiameter(.regular) == 16)
    }
}
