# Naruto Combo Macro V2 — build notes

This folder contains Objective-C source and a GitHub Actions workflow. It does not contain a compiled `.dylib` or an IPA.

## Build target

- Process: `DmIOS`
- Bundle ID: `org.nxnative.0100fa10190a0000`
- Theos target: `iphone:clang:latest:14.0`
- Architectures: `arm64`, `arm64e`
- Output needed by LiveContainer: `NarutoComboMacro.dylib`

## Build without a computer

Upload the project folder to a GitHub repository (including `.github/workflows/build.yml`). Open **Actions**, run **Build Naruto Combo Macro**, then download the `NarutoComboMacro-dylib` artifact from the completed workflow run.

## Runtime limitations — read before testing

1. The code uses a Theos/Ellekit-compatible hook. LiveContainer supports loading `.dylib` and `.framework` tweaks, but compatibility still depends on the target app and hook implementation.
2. `SkinTouch` is an `NSObject` stand-in, not a UIKit-created `UITouch`. The game may reject or mishandle those synthetic events.
3. Private `DmGamepad` ivars/selectors (`_key`, `_ring`, `refresh`, and touch handlers) are version-dependent.
4. Solo/Team Ultimate patterns are `X-X-A` and `X-X-X-A` based on the mapping supplied for this project; verify in Training Mode.
5. The current source has 5 macro shortcuts only. Unlimited custom-combo editing/persistence and the full Attack/Defense/Support/Chakra macro library are not implemented.
6. This source revision has not been compiled or tested on-device. A successful GitHub build would verify compilation only, not in-game touch injection.
