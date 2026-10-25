import XCTest
@testable import AuralVocalStudio

final class SmokeTests: XCTestCase {
    func testSmoke() {
        XCTAssertEqual(AcousticMath.frequency(forMidi: 69), 440.0)
    }
}
