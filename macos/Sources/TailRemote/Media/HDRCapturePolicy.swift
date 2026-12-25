enum HDRCapturePolicy {
    static func supportsHDR(
        isAppleSilicon: Bool,
        isSupportedOS: Bool,
        captureAPIAvailable: Bool,
        isHDRDisplay: () -> Bool
    ) -> Bool {
        isAppleSilicon && isSupportedOS && captureAPIAvailable && isHDRDisplay()
    }
}
