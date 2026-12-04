---
paths: ["app.json", "app.config.*", "eas.json", "plugins/**", "android/**", "ios/**"]
---

# Expo rules

- Config plugins and `app.json` changes are native changes: they need `eas build` (with approval) and a device test before production; Expo Go is not proof.
- Use the Expo SDK version pinned in `package.json` when reading docs; APIs change between SDKs.
- `expo install` (not `npm install`) for packages with native code, so versions match the SDK. Installs need approval.
