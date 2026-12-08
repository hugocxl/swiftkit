import SwiftUI
import Testing
@testable import SwiftUIKit

@Test func textRolesNeverExceedSemibold() {
    #expect(TextRole.allCases.count == 5)
    for role in TextRole.allCases {
        #expect(role.weight == .regular || role.weight == .semibold)
    }
}

@Test func headingBodyAndLabelShareOneSize() {
    #expect(TextRole.heading.textStyle == TextRole.body.textStyle)
    #expect(TextRole.label.textStyle == TextRole.body.textStyle)
    #expect(TextRole.label.isSecondary && !TextRole.heading.isSecondary && !TextRole.body.isSecondary)
    #expect(TextRole.heading.weight == .semibold && TextRole.label.weight == .regular)
}
