# Mobile release rules

- Any change to permissions, plugins, native libraries, the manifest / Info.plist or build configuration requires opening the **real build on a physical device** before production. Checking the manifest is not enough. Before blocking a permission, search for its use in the native code of the dependencies.
- Every build sent to a store, including internal testing, reserves its build code (Android `versionCode`, iOS `buildNumber`) in the plan's "Version codes" table before it is built. The next build uses the highest code in the table + 1.
- Manual tests on the device (taps, navigation, test purchases) are done by the user; the assistant prepares the build (a local build is low risk; a cloud or store build needs approval), gives the walkthrough and checks the screenshots.

**Why:** a released version crashed on launch on recent Android versions because a library used a permission blocked in the manifest; and builds from different branches fought over the same build code, so the store rejected the upload.
