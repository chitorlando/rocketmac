import Foundation
import Testing
import UninstallerFeature

struct VendorIdentityTests {
    private func identity(_ bundleID: String, developer: String? = nil) -> VendorIdentity {
        VendorIdentity(app: AppBundleInfo(url: URL(filePath: "/Applications/A.app"), bundleID: bundleID, name: "A", developerName: developer))
    }

    @Test func takesTheVendorFromTheBundleID() {
        #expect(identity("com.logi.ghub").bundleIDToken == "logi")
        #expect(identity("org.videolan.vlc").bundleIDToken == "videolan")
        #expect(identity("co.uk.example.app").bundleIDToken == "example")
    }

    @Test func skipsCodeHostsAndBundleIDsWithoutAVendor() {
        #expect(identity("io.github.rocketmac").bundleIDToken == nil)
        #expect(identity("com.ghub").bundleIDToken == nil)
        #expect(identity("com.hp.scan").bundleIDToken == nil)
    }

    @Test func neverRecognizesApple() {
        #expect(identity("com.apple.dt.Xcode", developer: "Apple").bundleIDToken == nil)
        #expect(identity("com.apple.dt.Xcode", developer: "Apple").developerName == nil)
    }

    @Test func recognizesFoldersNamedAfterTheVendorIgnoringADotAndCase() {
        let logi = identity("com.logi.ghub", developer: "Logitech")

        #expect(logi.confidence(inFolderNamed: "Logi") == .clear)
        #expect(logi.confidence(inFolderNamed: ".logishrd") == .clear)
        #expect(logi.confidence(inFolderNamed: "Logitech") == .clear)
        #expect(logi.confidence(inFolderNamed: "Blogi") == nil)
        #expect(logi.confidence(inFolderNamed: "Log") == nil)
    }

    @Test func folderNamedOnlyAfterTheDeveloperIsAPossibleMatch() {
        let app = identity("com.lghub.app", developer: "Logitech")

        #expect(app.confidence(inFolderNamed: "Logitech Shared") == .possible)
    }
}
