# Building Playport for iPhone

Generate the Xcode project with XcodeGen from the repository root. Choose an absolute build directory on your work drive.

```sh
xcodegen generate
xcodebuild -project Playport.xcodeproj -scheme Playport \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$PLAYPORT_BUILD_DIR" CODE_SIGNING_ALLOWED=NO build
```

For a physical iPhone, open the generated project in Xcode, select your development team under Signing & Capabilities, choose the paired iPhone as the destination, then build and run. The generated project is local. Use an unoccupied bundle ID for your development team if the default ID is unavailable.

To check debugger-free launch, stop the app in Xcode and open Playport from the iPhone Home Screen. The harness shows a Playport navigation title and an empty game library. Record the iPhone model, iOS version, Git commit, and launch outcome when reporting device validation.
