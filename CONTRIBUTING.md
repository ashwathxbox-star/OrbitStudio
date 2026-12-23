# Contributing

Thanks for your interest in improving OrbitStudio.

## Before you start

- Keep changes focused and describe the user-visible behavior they affect.
- For larger changes, open an issue first so the direction can be discussed.
- Do not commit build output, local machine settings, credentials, or private signing material.

## Build locally

Requirements are macOS 14 or later and Swift 5.9 or later. From the repository root:

```sh
swift build
swift run
```

To assemble a macOS app and disk image, run `./build-dmg.sh` on macOS. The script uses `hdiutil` and `codesign`; its output is ad hoc signed and not notarized.

## Changes and pull requests

- Explain the reason for the change and summarize the implementation.
- Include screenshots for visible interface changes when practical.
- State what you built or checked. Do not report checks that were not run.
- Keep documentation in sync with implemented behavior.

There is no automated test target in the current package.
