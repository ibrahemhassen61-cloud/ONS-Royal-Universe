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

## Optional no-billing host for a private beta

The root `render.yaml` is an opt-in blueprint for a single free Render Docker web service in Singapore, with automatic deployments off. Room records stay in the existing Firestore `asia-east2` database in Hong Kong; the token service would process requests in Singapore. Render is not the real-time audio transport. Do not apply the blueprint until the owner authorizes use of that Render account. Do not attach a payment method or upgrade either provider as part of this preview.

Before the first manual deploy, set the following directly in the host console, never in a repo, issue, or chat:

- `ZEGO_APP_ID` and the rotated `ZEGO_SERVER_SECRET` belonging to the intended voice project, after verifying the provider enforces the room login and publish privilege bits.
- Mount the dedicated Firebase credential as a Secret File named `firebase-service-account.json`, at Render's `/etc/secrets/` mount. Use only a dedicated least-privilege service identity for this test; never export credentials for a project owner or broad admin account. Prefer keyless workload identity where supported, and revoke a file key promptly after the private test. Do not turn off org security controls to create a key.

Free Render services may sleep. The app performs one on-demand, credential-free health check before an expired Render session, rather than keeping it awake in the background. A green health check only means the process responds; a private two-device voice test still determines readiness.

- [Render Blueprint reference](https://render.com/docs/blueprint-spec)
- [Render free service limits](https://render.com/docs/free)
- [Firebase Cloud Run billing requirements](https://firebase.google.com/docs/hosting/cloud-run)

## ONS display numbers

The authenticated profile route `POST /v1/profile` accepts an empty JSON object and returns only the caller's stable display ID. Normal accounts start at **1500000**, seven digits, and increment. Staff display IDs use a separate reserved pool from **1** to **154**; an authorized operator reserves one for an existing identity before that identity requests a normal ID. Under trusted application default credentials, run `node scripts/allocate-admin-id.mjs <firebase-uid>` with the dedicated project's `FIREBASE_PROJECT_ID`. Never paste a UID or an admin credential into a support chat. The command rejects changing a number that was already assigned as public.

Both counters and mappings are server-only Firestore documents updated in a transaction. The display number is neither the Firebase UID nor an administrator role. Administrator privileges would require separately verified authorization. Clearing app storage or switching to a different anonymous Firebase identity does not transfer the number; future account linking must preserve the original UID.

The repository contains 100 VIP display numbers in one catalogue shared with Android. A verified VIP grant can reserve one number for 30 days, atomically, without changing the underlying ONS ID. The number becomes available again after expiry and the profile falls back to the base number. A used grant cannot extend a lease by replaying it. The only public route reads the authenticated user's own effective number. **There is no live purchase or renewal route yet**; it needs a verified VIP entitlement and a server-side wallet transaction producing an auditable grant. The catalogue never asserts live availability.

Noble display numbers are a separate ten-item catalogue: only seven identical digits, including `0000000`. They are excluded from VIP and normal allocation, and displayed as text to retain leading zeroes. In this branch they are reserved and previewable, not an activated purchase or lease system.
