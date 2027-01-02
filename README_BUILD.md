# Naruto Combo Macro V2 — Theos project scaffold

## Target identified from the supplied IPA
- Bundle identifier: `org.nxnative.0100fa10190a0000`
- Executable/process: `DmIOS`
- App version: `1.7.1`
- MinimumOSVersion in supplied IPA: `26.0`

## Project files
- `Tweak.m`: supplied experimental HUD/touch source.
- `Makefile`: Theos build configuration.
- `control`: Debian package metadata.
- `NarutoComboMacro.plist`: bundle filter for the target app.

## Build (on a Mac/Linux machine with Theos installed)
```sh
make clean package
```

The expected output is a `.deb` package under `packages/`, not an IPA.

## Important compatibility limitations
1. This project is a jailbreak/Substrate-style tweak package. Building it does not inject it into an ordinary IPA and does not make it installable through LiveContainer by itself.
2. The source creates a `SkinTouch` NSObject stand-in instead of a UIKit-created `UITouch`. Runtime compatibility is unverified and the game may reject or mishandle synthetic touches.
3. Private `DmGamepad` ivars/selectors (`_key`, `_ring`, `refresh`, and touch handlers) are version-dependent. Verify against the exact target binary before using.
4. The M1 sequence currently assumes A -> B -> B -> Y -> X -> X -> X -> A. Verify the game's actual controller mapping and animation timing. This is not confirmed as a working in-game combo.
5. No compilation or on-device test has been performed in this environment. Do not install on the only copy of the game; keep a clean backup.

## Target details
The bundle filter is based on `CFBundleIdentifier` read from the supplied IPA's `Payload/DmIOS.app/Info.plist`.


## V2 PRO HUD update (2027-01-02)

The shortcut HUD now separates the two documented Ultimate sequences into distinct one-shot buttons:
- SOLO ULT: X, X, A
- TEAM ULT: X, X, X, A
- LEADER left / right and HIDE remain available.

Important validation notes:
- The sequence labels are based on the controller mapping supplied for this project; test in Training Mode before relying on them in a match.
- This source package is not a compiled IPA. A successful Theos build does not prove that the tweak can be injected or that synthetic touch events are accepted by this game/LiveContainer.
- Adjustable timing controls and the remaining Attack / Defense / Support / Chakra macro library are not implemented in this update. They require verified game-input sequences and runtime testing; do not treat them as finished features.
