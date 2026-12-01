# Gmail Creator Manager

Arabic Flutter app for a manual Google-account signup checklist and personal account-record tracker. It does **not** automate account creation, bypass verification/CAPTCHA, evade rate limits, or promise ban-free creation.

## Build APK
1. Upload this project to a GitHub repository.
2. Open Actions and run **Build Android APK** (or push a commit).
3. Download the `Gmail-Manager-APK` artifact from the completed workflow.

## Local build
`flutter pub get && flutter build apk --release`

Account records are stored locally on the device using SharedPreferences. Do not store passwords or recovery codes in this app.
