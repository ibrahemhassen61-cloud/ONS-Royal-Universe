# ONS connected voice beta

This source is not a hosted service. The Android preview still uses its labeled manual debug path unless real public client configuration is supplied. A release build without configuration does not use the manual path.

## What is connected

- The app can sign in anonymously with Firebase, create a room through an HTTPS service, and ask that service for a short-lived ZEGOCLOUD token for a particular room. The token is renewed in memory; it is not saved to device settings.
- The Firebase ID token is verified on the server. A room owner is the verified UID that created it, not a flag sent by the app. An invited audience member receives permission to listen, not publish. Approved speaker promotion is a separate future change; the seats are locked in this voice beta.
- New online rooms use server-generated codes. Old local-preview invitations do not grant access to online rooms.
- This beta does not claim production-ready login/accounts, moderation, or two-device audio. A room code is a shareable invitation. Do not use it for confidential calls.

## Set up a test service

1. Use a dedicated Firebase project and register the Android application ID used by the ONS build (currently `com.ons.ons`). Enable anonymous Firebase Authentication and Firestore. Make the two server collections inaccessible directly from the client. Use the supplied `firestore.rules` in a fresh voice-only project, or merge the equivalent protections with reviewed existing rules. In an existing project, no wildcard allow rule should grant these paths. The rate-limit collection can use TTL on `expiresAt`.
2. Run locally with Node 22+, `npm ci`, `npm run install:zego`, and `npm start`. The installer uses an immutable upstream revision and verifies its SHA-256. For a hosted test, build the Dockerfile with `voice-server` as the build context. Use a dedicated runtime service identity with only the Firestore and Firebase Auth permissions it needs. No shared account key in the repo or image. The runtime requires `FIREBASE_PROJECT_ID`, `ZEGO_APP_ID`, and `ZEGO_SERVER_SECRET` via environment/secret manager. This service must be reached over trusted HTTPS. Verify actual cloud costs and access before deployment.
3. In the ZEGOCLOUD project, confirm Token04 room-login and stream-publish privilege enforcement is enabled by the provider. Until those controls are verified with the real project, do not expose this beta to general users. Use a freshly rotated secret if an older one was previously exposed. Never put the ZEGOCLOUD Server Secret or a Firebase service account key in Flutter, GitHub, or chat.
4. Supply the public Firebase Android client configuration and HTTPS URL in the Android build: `ONS_VOICE_ENDPOINT`, `ONS_FIREBASE_API_KEY`, `ONS_FIREBASE_APP_ID`, `ONS_FIREBASE_SENDER_ID`, `ONS_FIREBASE_PROJECT_ID`. The GitHub workflow reads public repository Variables of those exact names; these are not server credentials. All five must be passed together. If none are set, the debug APK remains a local preview.
5. On two Android devices with distinct Firebase identities, create a room, copy the invite, and enter the same room on the second device. Confirm the owner can speak and the guest can hear without pasting a service token; confirm the guest is read-only for audio. Rejoin as each device and check token refresh, then test on different networks. Keep this installed privately until abuse controls, access checks, and operational alerts are verified; the current UID-based quotas do not stop distributed sign-up abuse.

## Checks

`npm test` uses an isolated HTTP server, mock Firebase identities and an in-memory store. It checks auth, role derivation, room-bound tokens, request limits, and no credential caching. A passing run proves the logic exercised by those tests, not real microphone playback or cloud permissions.

- [Firebase guest sign-in](https://firebase.google.com/docs/auth/flutter/anonymous-auth)
- [Verify Firebase ID tokens on the server](https://firebase.google.com/docs/auth/admin/verify-id-tokens)
- [ZEGOCLOUD Flutter room tokens and renewal](https://www.zegocloud.com/docs/uikit/live-audio-room-kit-flutter/advanced-features/use-tokens-for-authentication)
