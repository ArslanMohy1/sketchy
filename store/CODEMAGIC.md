# Publishing Sketchy with Codemagic (Google Play & App Store)

Codemagic builds Sketchy in the cloud from `codemagic.yaml` at the project root, signs Android and iOS release binaries, and uploads them to Google Play and App Store Connect.

- **Bundle / Application ID:** `pk.rextech.sketchy`
- **Flutter version pinned in `codemagic.yaml`:** `3.47.2`
- **Shared Rex Technologies Codemagic resources reused:**
  - Environment variable group: `google_play` (`GCLOUD_SERVICE_ACCOUNT_CREDENTIALS`)
  - Developer Portal integration: `FruitFeast ASC`
  - iOS Distribution certificate reference: `fruitfeast_upload`
  - Notification email: `support@rextech.pk`

---

## 1. One-time Google Play setup

1. **Create the app in Play Console** (`pk.rextech.sketchy`, app name **Sketchy**, category Art & Design, free).
2. **Upload keystore generated:** `C:\Users\JARVIS\Sketchy-signing\sketchy-upload.jks` (alias `upload`, passwords saved in `C:\Users\JARVIS\Sketchy-signing\key.properties.backup` and linked via git-ignored `android/key.properties`).
3. **Upload the very first `.aab` manually.** Google Play's publishing API rejects uploads for an app that has never had an initial manual release:
   - Upload `C:\Users\JARVIS\Sketchy-signing\Sketchy.aab` (built from `build/app/outputs/bundle/release/app-release.aab` and signed with `sketchy-upload.jks`) in Play Console: **Testing > Internal testing** (or **Closed testing**) **> Create new release > Upload `.aab`** and opt in to **Play App Signing**.
   - Once that first bundle is uploaded in Play Console, every subsequent Codemagic build uploads automatically.
4. **Invite your Play Console service account:**
   - In Play Console > **Users and permissions**, make sure the existing service account from `google_play` (`...iam.gserviceaccount.com`) has **Release to testing tracks** and **Release to production** permissions for **Sketchy** as well.

---

## 2. One-time Apple Developer & App Store Connect setup

1. **Register the App ID:**
   - Apple Developer Portal > **Certificates, Identifiers & Profiles > Identifiers > + > App IDs > App**.
   - Bundle ID (Explicit): **`pk.rextech.sketchy`**, Description: **Sketchy**.
   - No extra capabilities are required (`NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSPhotoLibraryAddUsageDescription`, `NSMicrophoneUsageDescription`, and `ITSAppUsesNonExemptEncryption=false` are already configured in `ios/Runner/Info.plist`).
2. **Create the App Store Connect record:**
   - App Store Connect > **Apps > + > New App**.
   - Platform: **iOS**, Name: **Sketchy**, Bundle ID: **`pk.rextech.sketchy`**, SKU: `pk.rextech.sketchy`.
   - Open **App Information** in App Store Connect and copy the numeric **Apple ID** (e.g. `6850092036`).
   - Paste that number into `codemagic.yaml` under `ios-release.environment.vars.APP_STORE_APPLE_ID` and commit.
3. **Create the App Store provisioning profile:**
   - Apple Developer Portal > **Profiles > + > Distribution > App Store Connect**.
   - Select App ID **`pk.rextech.sketchy`**, select your existing **Apple Distribution** certificate (the same cert uploaded to Codemagic as `fruitfeast_upload`), name it `Sketchy App Store`, and download `.mobileprovision`.

---

## 3. One-time Codemagic setup

1. Open [codemagic.io](https://codemagic.io) and add the `ArslanMohy1/sketchy` GitHub repository. Choose **`codemagic.yaml`** as the build configuration.
2. **Android keystore (`sketchy_upload`):**
   - Team settings > **Code signing identities > Android keystores > Add**:
   - Upload `C:\Users\JARVIS\Sketchy-signing\sketchy-upload.jks`, enter keystore/key passwords from `C:\Users\JARVIS\Sketchy-signing\key.properties.backup` and alias (`upload`), and set **Reference name** to **`sketchy_upload`**.
3. **iOS provisioning profile (`sketchy_appstore`):**
   - Team settings > **Code signing identities > iOS provisioning profiles > Add**:
   - Upload the `.mobileprovision` file for `pk.rextech.sketchy` and set **Reference name** to **`sketchy_appstore`**.
   - (No need to re-upload the iOS Distribution certificate if `fruitfeast_upload` is already in Team settings; otherwise upload your `.p12` as `fruitfeast_upload`.)
4. **Google Play credentials (`google_play`):**
   - App > **Environment variables** (or Team variables): ensure the **`google_play`** group containing `GCLOUD_SERVICE_ACCOUNT_CREDENTIALS` is enabled for the Sketchy app.
5. **App Store Connect integration (`FruitFeast ASC`):**
   - Ensure the Team integration **`FruitFeast ASC`** is enabled for the Sketchy app under App settings > **Integrations** (or automatic via Team settings).

---

## 4. Store Listing & Privacy Policy Checklist

- **Privacy Policy URL (required by both Google Play & App Store Connect):**
  Live URL: `https://atifjaveid.github.io/sketchy-legal/privacy-policy.html` (source in `legal/`, hosted via `atifjaveid/sketchy-legal`).
  Terms URL: `https://atifjaveid.github.io/sketchy-legal/terms.html`
- **Google Play Data Safety:** Sketchy operates 100% on-device with no server uploads, accounts, or analytics — declare **No data collected or shared**.
- **App Store Review Notes:**
  - Camera (`AR Tracing`), Photo Library (`Pick Reference` / `Profile Avatar` / `Save to Gallery`), and Screen Recording (`Timelapse`) all run locally on device with no sign-in required.
  - Note: Test `AR Tracing` and `Save Timelapse` on a physical iPhone (Simulator has no physical camera).

---

## 5. Releasing Updates

- Bump the version in `pubspec.yaml` (e.g. `1.0.1+1`; Codemagic automatically calculates `--build-number` as `latest + 1` on both stores).
- Push a `v*` tag (`git tag v1.0.0 && git push origin v1.0.0`) or click **Start new build** in Codemagic and pick `android-release` or `ios-release`.
- **Android** uploads as a draft release to the `internal` track (change `GOOGLE_PLAY_TRACK` in `codemagic.yaml` to `alpha`, `beta`, or `production` when ready).
- **iOS** uploads to App Store Connect / TestFlight (`submit_to_testflight: false` leaves beta distribution manual until ready for review).
