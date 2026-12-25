import XCTest
@testable import TailRemote

final class HDRCapturePolicyTests: XCTestCase {
    func testOlderCompilerMustNotAdvertiseHDR() {
        XCTAssertFalse(
            HDRCapturePolicy.supportsHDR(
                isAppleSilicon: true, isSupportedOS: true, captureAPIAvailable: false
            ) { true },
            "HDR must not be advertised when captureDynamicRange cannot be configured"
        )
    }

    func testIntelMustNotAdvertiseHDR() {
        XCTAssertFalse(HDRCapturePolicy.supportsHDR(
            isAppleSilicon: false, isSupportedOS: true, captureAPIAvailable: true
        ) { XCTFail("Must not query the display on Intel"); return true })
    }

    func testOlderOSMustNotAdvertiseHDR() {
        XCTAssertFalse(HDRCapturePolicy.supportsHDR(
            isAppleSilicon: true, isSupportedOS: false, captureAPIAvailable: true
        ) { XCTFail("Must not query the display on older macOS"); return true })
    }

    func testSDRDisplayMustNotAdvertiseHDR() {
        XCTAssertFalse(HDRCapturePolicy.supportsHDR(
            isAppleSilicon: true, isSupportedOS: true, captureAPIAvailable: true
        ) { false })
    }

    func testSupportedHDRDisplayAdvertisesHDR() {
        XCTAssertTrue(HDRCapturePolicy.supportsHDR(
            isAppleSilicon: true, isSupportedOS: true, captureAPIAvailable: true
        ) { true })
    }
}
