# Shevet Chen iPhone app (App Store)

This folder is the native iPhone app. It's a [Capacitor](https://capacitorjs.com) shell that opens the live site
(`https://avivloya.github.io/shevet-chen/`) and adds native features:

- **Face ID** lock with Apple's real Face ID (no passkey sheet), via a small native plugin in `ios/App/App/CapacitorView.swift`.
- **Push notifications** through Apple's push service (APNs). The Cloudflare worker (`cheny/worker.js`) sends them.
- Haptics, status bar, splash screen, offline screen (`www/offline.html`).
- Camera (QR check-in), microphone (voice messages) and location (check-in) work inside the app.

The app loads the website, so **every change pushed to the site shows up in the app too**. You only need a new
App Store build when something in this folder changes.

Inside the app, `bridge.js` sees `window.Capacitor` and switches to the native features. It also hides "Continue with Google",
because Google blocks sign-in inside apps. People who used Google before tap **Forgot password** to set a password.

| | |
|---|---|
| App name | Shevet Chen |
| Bundle ID | `com.avivloya.shevetchen` |
| iPhone only, portrait | iOS 16 and newer |

---

## 1. Apple Developer website (one time)

On [developer.apple.com/account](https://developer.apple.com/account):

1. **Identifiers › +** › App IDs › App.
   Description `Shevet Chen`, Bundle ID **Explicit** `com.avivloya.shevetchen`.
   Under Capabilities, tick **Push Notifications**. Continue › Register.
2. **Keys › +**. Name `Shevet Chen push`, tick **Apple Push Notifications service (APNs)**, Configure ›
   environment **Sandbox & Production**. Continue › Register › **Download** the `.p8` file (you can only download it once).
   Write down the **Key ID**. Your **Team ID** is at the top right of the page (Membership details).

## 2. App Store Connect (one time)

On [appstoreconnect.apple.com](https://appstoreconnect.apple.com) › **Apps › + › New App**:
iOS, Name `Shevet Chen` (if it's taken, try `Shevet Chen Tzofim`), language English, Bundle ID `com.avivloya.shevetchen`,
SKU `shevetchen`, User Access Full Access.

## 3. Build and upload from your Mac

One time: install **Xcode** from the Mac App Store and open it once. Install **Node.js 24** from [nodejs.org](https://nodejs.org).

Then in Terminal:

```bash
git clone https://github.com/avivloya/shevet-chen.git
cd shevet-chen/ios-app
npm ci
npx cap sync ios
npx cap open ios
```

In Xcode:

1. Click **App** at the top of the left sidebar › target **App** › **Signing & Capabilities**.
   Tick **Automatically manage signing**, Team = your developer account.
   If Push Notifications isn't listed, click **+ Capability** › Push Notifications.
2. Try it on your phone first (optional): plug in your iPhone, pick it at the top, press ▶︎.
3. At the top, pick **Any iOS Device (arm64)**. Menu **Product › Archive**.
4. When the Organizer opens: **Distribute App › App Store Connect › Distribute**. Wait for "Uploaded".
5. For the next upload, raise **Build** by 1 (General tab › Identity) before archiving again.

Later, to update: `git pull`, then `npx cap sync ios` and archive again.

No Mac handy? `codemagic.yaml` in the repo root builds and uploads in the cloud with [Codemagic](https://codemagic.io).
It needs an App Store Connect API key named `Shevet Chen` in Codemagic, plus a distribution certificate and an App Store profile
under Codemagic's Code signing identities.

## 4. TestFlight

The build shows up in App Store Connect › your app › **TestFlight** after 10 to 30 minutes.

- **You:** Internal Testing › + › add yourself. Install the **TestFlight** app on your iPhone and accept the invite.
- **The shachbag:** External Testing › + new group › add the build. Fill in Test Information (a short "what to test" and an email).
  The first external build gets a quick Beta App Review (usually under a day). Then turn on the **public link** and send it in Chen Announcements.

## 5. Notifications (worker settings)

Notifications need the Cloudflare worker to be running (the same one as Cheny, `window.CHENY_URL` set in `firebase-config.js`).
In Cloudflare › Workers › the worker › Settings › Variables, add:

| Name | Type | Value |
|---|---|---|
| `APNS_KEY` | Secret | open the `.p8` from step 1.2 in TextEdit, copy everything, paste |
| `APNS_KEY_ID` | Text | Key ID from step 1.2 |
| `APNS_TEAM_ID` | Text | your Team ID |

Then paste the new `cheny/worker.js` into the worker and deploy.

Builds you run straight from Xcode with ▶︎ use Apple's test servers. To get notifications on those, also add `APNS_SANDBOX` = `1`.
Remove it again for TestFlight and the App Store.

## 6. Firestore rules

`firestore.rules` changed so people can delete their own account. Paste it into Firebase › Firestore › Rules › Publish.

## 7. App Store submission (unlisted)

In App Store Connect › your app:

1. **App Information:** Category Productivity (second: Social Networking). Age rating questionnaire (all "None" is likely right).
2. **App Privacy:** Privacy Policy URL `https://avivloya.github.io/shevet-chen/privacy.html`. Data types collected, all
   *linked to the user*, *not used for tracking*: Name, Email, Phone number, Photos (profile picture), Audio (voice messages),
   Other user content (messages, peulot), User ID, Precise location (only at check-in). Purpose: App functionality.
3. **Version page:** screenshots for the 6.9" iPhone (1320 × 2868), description, keywords, Support URL
   `https://avivloya.github.io/shevet-chen/support.html`, pick the build.
4. **App Review Information:** turn on **Sign-in required** and give a working **demo account**.
   Make one with a spare email, sign up in the app as a Madrich, and approve it under People.
   In **Notes**, write something like:

   > Shevet Chen is a private staff app for the senior staff of one branch of the Israel Scouts (Tzofim).
   > New accounts must be approved by the staff leaders, so please use the demo account above.
   > Native features: Face ID lock (Settings), push notifications, location check-in, QR scanning, voice messages.
   > Account deletion: Settings › My account › Delete my account.
   > **This app is intended for unlisted distribution.**

5. Set version release to **Manually release this version**, then **Add for Review › Submit**.
6. Right after submitting, fill in Apple's [unlisted app request form](https://developer.apple.com/support/unlisted-app-distribution/).
   When both are approved you get a private App Store link. Only people with the link can find the app.
