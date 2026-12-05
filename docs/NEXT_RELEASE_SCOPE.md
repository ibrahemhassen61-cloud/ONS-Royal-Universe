# ONS — Next Release Acceptance Scope

Status: product requirements approved; NOT a claim of implemented functionality.

## Navigation and visual language
- Black, violet and gold royal visual identity; crowned purple dragon mascot.
- Account dashboard: compact icons, four per row, in the agreed ordering.
- Royal profile: cover, portrait, frames, name/ID, badges, posts, profile, honor and relationship sections.
- Royal rooms: microphone layout, room administration, gift tray, chat and emoji controls; overlays must not obstruct microphone seats.
- Appearance catalogue: frames, entry effects, backgrounds, chat decorations, profile cards, microphone effects.
- Store, games, trending rooms, and notifications screens.

## Exactly three progression systems
1. VIP: cumulative verified top-ups.
2. Noble: purchased membership with diamonds (Knight, Duke, Lord, Emperor, Sultan etc.; exact levels/prices to confirm).
3. Honor Level (مستوى الشرف): cumulative value of gifts sent. Bronze/Silver/Gold etc. Separate from VIP and Noble. No fourth dragon rank system.

## ONS Store
- ONE unified متجر أُنس, not multiple confusing stores.
- 160 general gifts, available to everyone; prices from 100 to 5,000,000 ONS coins.
- Separate tabs/filters for VIP and Noble exclusive gifts. Exclusive gift count and price points remain to be finalized.
- Each gift has its own visual and audio treatment. Effects scale with value:
  * 100–9,999: light
  * 10,000–19,999: premium
  * 20,000–29,999: stronger
  * 30,000–99,999: cinematic
  * 100,000–999,999: royal multi-stage
  * 1,000,000–5,000,000: legendary and global announcement
- For gifts >= 1,000,000 coins: sender, recipient, gift and price appear in non-blocking banners across active rooms and in notifications, with safe queueing and room access checks.

## Delivery boundary
- Deliver polished, navigable Flutter screens, original asset previews and local interactions first.
- Authentication, identity, server-side coin balances, purchases, cumulative charging, entitlement checks, honor progression, real gifting, cross-room announcements, real-time occupancy/trending, voice and moderation require secure backend integrations and end-to-end verification.
- Never represent mocked balances, payments, ownership, user statistics, or cross-room events as live.
- Build and test APK via GitHub Actions; resolve analyzer/build failures before release.

## Compact mobile-first UI — mandatory
- Use the user's previously approved reference layout and ordering; do not substitute oversized cards or icons.
- Keep icon sizes around 20–24 logical pixels in account navigation, with four compact items per row.
- Design for a single phone viewport: prioritize the most important actions and content above the fold, avoid unnecessary vertical scrolling; allow scrolling when accessibility or content length requires it.
- Dense but readable gift grids, restrained shadows/glow, consistent spacing and typography, and comfortable tap targets (at least 44–48 logical pixels).
- Room microphone seats, chat composer, gift controls and overlays must fit without collisions or blocking essential controls.
- Verify on small Android screens and at larger accessibility text scales before release.

## Room microphone layout and Couples (approved addition)
- Owner microphone/seat is a separate prominent seat centered at the top of the room.
- Eight ordinary microphone seats BELOW owner, arranged in two rows of four (4 x 2), not including owner.
- Advanced rooms: optional host/presenter microphone (مايك المضيف) directly beside owner's seat, controlled by room owner; owner opens it for a presenter or invited guest during a segment and closes it afterward. Hidden when disabled; NOT a couples seat.
- Couples (الكابلز) relationship progression is a distinct social feature, NOT a fourth global VIP/Noble/Honor rank system.
- Couples earn romantic cosmetic effects by couple level: subtle hearts at early levels, animated luminous link at intermediate levels, exclusive enhanced links at high levels.
- When a verified couple occupies adjacent ordinary microphone seats, show their unlocked romantic connecting line/effects without obstructing seats, chat, or room controls.
- Relationship verification, couple progression, real-time seating synchronization, owner settings and effects across clients require backend integration; local UI can preview these before integration.

## Advanced rooms and family stewardship — approved direction
- Advanced rooms (الرومات المتقدمة) are persistent family-associated rooms, not a decorative family badge.
- Each family initially has one advanced room; eligibility/activation rules must be validated when backend is designed.
- Family owner controls assignment: retain the advanced room or delegate its management to another family member. The room remains associated with the family when management changes.
- Additional advanced room capacity unlocks at a higher family progression milestone (user gave family level 10 as an example), allowing two advanced rooms; exact threshold remains to be agreed.
- Display progression as named stages/tiers, not a cluttered list of numeric levels 1–10; stage names and unlock requirements to be agreed.
- Family ownership, role delegation, persistent rooms, eligibility and capacity enforcement require authenticated server-side data and permissions.

## Family system clarification — latest approved direction
- Exact name of the optional seat: **مايك العشيق** (not مايك المضيف). This is one extra seat beside room owner, controlled (open/close) by room owner; can host an invited presenter for an event. Unlocks at ROOM level 3, not available at room level 1.
- Family creation costs a proposed **1,000,000 diamonds**; server must enforce verified payment before activation. This amount is currently a product specification, not a live price.
- A newly established family starts with one ordinary persistent room at room level 1, with owner seat and eight ordinary seats in 4x2 layout.
- Family progression comes from member contributions, qualifying top-ups and gifts exchanged between family members. Prevent circular gift-farming and double-counting in server-side rules; exact weights and limits remain to be set.
- Family progression uses a chronological series of named ranks for user-facing display, with numeric internal thresholds for feature unlocks (including room level 3).
- Advanced family rooms gain richer cosmetic/decorative room levels and unlockable features as progression increases.
- Family owner can retain room management or assign it to a family member; family retains ownership of the room.
- A second advanced room at family level 10 was previously suggested as an example, not yet a final threshold.
- Couples' adjacent-mic romantic effects remain a separate relationship feature and should not be conflated with مايك العشيق.
