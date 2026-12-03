import XCTest
@testable import Tippi

/// The shipped prompt catalogue itself: ids, titles, wording rules.
/// Pure reads of `DemoPrompt.builtIn`, no defaults touched.
@MainActor
final class BuiltInPromptCatalogTests: XCTestCase {

    func testIdsAreUnique() {
        let ids = DemoPrompt.builtIn.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count, "duplicate built-in id")
    }

    func testEveryBuiltInHasALocalizedTitle() {
        for p in DemoPrompt.builtIn {
            XCTAssertNotEqual(p.title, "prompt.\(p.id)", "missing Localizable.strings entry for \(p.id)")
        }
    }

    /// Prompts must not model the dash-as-connector habit they tell the model to avoid.
    func testInstructionsContainNoEmDash() {
        for p in DemoPrompt.builtIn {
            XCTAssertFalse(p.systemPrompt.contains("—"), "em dash in prompt \(p.id)")
        }
    }

    func testChainStepsExist() {
        let ids = Set(DemoPrompt.builtIn.map(\.id))
        for p in DemoPrompt.builtIn where p.isChain {
            for step in p.pipeline ?? [] { XCTAssertTrue(ids.contains(step), "\(p.id) → unknown step \(step)") }
        }
    }

    /// Removed built-ins (03.12.: `keypoints`, `explainForChild`) can still sit in a user's saved order;
    /// they must be skipped, not crash or leave a gap.
    func testRemovedIdsInSavedOrderAreIgnored() {
        let result = DemoPrompt.ordered(builtIn: DemoPrompt.builtIn, custom: [], edits: [:],
                                        order: ["keypoints", "explainForChild", "improve"])
        XCTAssertEqual(result.count, DemoPrompt.builtIn.count)
        XCTAssertFalse(result.contains { $0.id == "keypoints" || $0.id == "explainForChild" })
    }
}
