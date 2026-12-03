# ONS voice integration plan

The ZEGOCLOUD Live Audio Room Flutter package is installed in pubspec.yaml.

## Security boundary
Never commit AppSign, ServerSecret, or temporary tokens to this public repository. The credentials previously displayed in screenshots should be rotated before production use. A temporary token generated in the console is not a production token service.

## Required backend before production voice
1. Authenticate users (e.g. Firebase Authentication).
2. Implement an authenticated server endpoint that verifies the user and room access, then issues short-lived ZEGOCLOUD tokens using server-side secrets.
3. Persist room owner, member roles, room IDs, and allowed mic-seat counts (4, 6, 8, 12) in a database with authorization rules.
4. Enforce room owner/moderator actions server-side and sync seat changes to all connected clients.
5. Integrate the SDK's token-based login with the backend, then test voice between two physical devices.

## Current limitations
The app's room ownership and seat-count settings are currently local to a device, not server-enforced. Voice, admin permissions and room presence are not yet functional.
