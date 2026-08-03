# Dating App — UI Design Specification

Reverse-engineered from the provided screen-recording. This document is the source of truth for rebuilding the UI (Flutter) so it matches the video as closely as possible.

Reference frame size: iPhone-style viewport, 400×896 logical px captured (scale to standard 390×844 / 393×852 Flutter device). All values below are expressed at a **390pt-wide baseline** (iPhone 14/15 class) — scale proportionally for other device widths.

---

## 1. Global Design Tokens

### 1.1 Colors

| Token | Hex | Usage |
|---|---|---|
| `bg.page` | `#F3ECE4` | App scaffold background (warm cream/beige) |
| `bg.card` | `#FFFFFF` | Cards, sheets, bottom nav bar |
| `bg.dark` | `#141414` | Photo-card overlay chips, dark pill backgrounds |
| `text.primary` | `#1A1A1A` | Headings, names |
| `text.secondary` | `#6B6B6B` | Sub-labels, meta text |
| `text.onDark` | `#FFFFFF` | Text over photos |
| `brand.primary` | `#C2185B` (rose) | Primary accent — active nav, buttons, links, badges |
| `brand.gradientStart` | `#E85D75` | Gradient / CTA button start |
| `brand.gradientEnd` | `#C2185B` | Gradient / CTA button end |
| `accent.red` | `#E63950` | "ABOUT", section eyebrows, small icons |
| `accent.green` | `#2ECC71` | Online-status dot, "Live" badge, match % dot |
| `accent.blue` | `#3B9AE1` | "Match %" badge dot |
| `accent.gold` | `#E8A93B` | "Reply time" badge dot, coin icon |
| `divider` | `#ECE6DE` | Hairline dividers on cream bg |
| `divider.onWhite` | `#F0F0F0` | Hairline dividers inside white cards |
| `shadow` | `rgba(0,0,0,0.12)` | Card elevation |
| `overlay.scrim` | `linear-gradient(180deg, rgba(0,0,0,0) 0%, rgba(0,0,0,0.75) 100%)` | Bottom of photo cards for text legibility |

### 1.2 Typography

Primary font family: **"Poppins" / "SF Pro Rounded"-style geometric sans** (use `Poppins` — closest free match to the video's rounded, friendly, geometric sans). Fallback: `-apple-system, "Segoe UI", Roboto, sans-serif`.

| Style | Size | Weight | Line-height | Usage |
|---|---|---|---|---|
| `display` | 24sp | 700 | 1.2 | Name + age on card ("Shraddha 21") |
| `h1` | 22sp | 700 | 1.25 | Screen titles ("Messages", "Date Now", "Notifications") |
| `h2` | 17sp | 700 | 1.3 | Section titles ("Relationship Progress", "Compliment Ideas") |
| `body` | 14sp | 400–500 | 1.4 | Card meta lines, chat text |
| `bodyBold` | 14sp | 600 | 1.4 | Emphasized meta ("Aanya, 25") |
| `caption` | 12sp | 500 | 1.3 | Badge text, timestamps |
| `eyebrow` | 11sp | 700, letter-spacing 0.08em, uppercase | 1.2 | "ABOUT", "THE BASICS", "TODAY" |
| `button` | 15sp | 600 | 1 | CTA buttons |

### 1.3 Spacing scale

`4 / 8 / 12 / 16 / 20 / 24 / 32` px — 16px is the standard screen horizontal padding.

### 1.4 Radii

| Element | Radius |
|---|---|
| Photo card (main swipe card) | 28px |
| Standard content card / sheet | 20px |
| Pills / chips / buttons | 999px (full pill) |
| Small icon buttons (circular) | 999px (44×44) |
| Bottom sheet top corners | 24px |
| Compliment idea rows | 16px |

### 1.5 Elevation

Cards: `box-shadow: 0 8px 24px rgba(0,0,0,0.10)`.
Bottom nav bar: `box-shadow: 0 -2px 12px rgba(0,0,0,0.06)`.
Floating rose button on card: `0 4px 10px rgba(0,0,0,0.25)`.

### 1.6 Motion

| Interaction | Spec |
|---|---|
| Swipe card (drag) | Card follows finger 1:1; rotates up to ±15° proportional to horizontal drag; a circular drag-handle "thumb" indicator appears at touch point |
| Swipe release (past threshold) | Card flies off-screen in drag direction over 250–300ms, `ease-out`, with rotation continuing; next card underneath scales from 0.94→1.0 and fades in |
| Swipe release (under threshold) | Card springs back to center, 300ms `spring/ease-out` |
| Tap "Like" (rose icon) | Rose icon scales 1→1.3→1 (150ms) + small particle/heart pop; toast "Rose + 💬 Comment sent! ✨ Opening chat…" slides up from bottom of card, auto-dismiss ~1.5s, then navigates to Chat |
| Bottom sheet open (compliment box) | Slides up from bottom, 280ms ease-out, over a dimmed scrim on the card behind |
| Tab switch (compliment categories: Sweet/Playful/Admiring/Flirty) | Selected pill cross-fades bg to rose-filled, 150ms; list content cross-fades |
| Bottom nav tap | Icon + label tint transitions rose↔grey over 150ms; no page slide (instant swap / fade 100ms) |
| Detail-profile scroll | Standard vertical scroll; the photo header collapses/parallaxes slightly as you scroll past it (photo stays pinned height, content scrolls over it) |
| Pull to refresh (Home) | Standard Material/Cupertino refresh spinner at top of feed |

---

## 2. Screen-by-Screen Spec

### 2.1 Home Screen (API-integrated)

**Structure (top → bottom):**

1. **Status bar** (system).
2. **Top app bar** (56px tall, white bg, inside `bg.page` safe area):
   - Left: circular hamburger-menu button, 44×44, white bg, `☰` icon, subtle shadow.
   - Center: pill button "🔴 Daily 25" — dark charcoal (`#282828`) pill, white text 14/600, small rose dot before text (remaining daily swipe/like count).
   - Right: 3 circular icon buttons, 40×40 each, white bg, 8px gap:
     - Lightning/boost icon
     - Sliders/filter icon
     - Bell (notifications) icon with small red unread dot top-right
3. **Card Stack** (the core Home content) — occupies remaining screen height minus bottom nav:
   - One primary swipeable **Profile Photo Card** centered, `radius 28`, full-bleed profile photo, next card(s) peeking behind at slightly smaller scale (stack effect, 2 cards visible behind at -6px/-12px vertical offset and 0.96/0.92 scale).
   - **Top-left**: circular "undo/rewind" button (44×44, white, `↺` icon).
   - **Top-right**: circular "more" button (44×44, white, `⋮` icon).
   - **Bottom gradient overlay** on the photo for text legibility.
   - **Badge row** (over the gradient, ~90px from card bottom): 3 dark pill chips, 8px gap, each with colored leading dot + text:
     - `● 74% Match` (blue dot)
     - `● 98% Trust` (green dot)
     - `● ~5m Reply` (gold dot)
   - **Name row**: `"{Name} {Age}"` bold white 24sp + small pink verified-checkmark badge (16px circle).
   - **Meta lines** (white, 13sp, icon + text, 4px vertical gap):
     - 📍 `{city} · {distance} km away`
     - 💼 `{job title} · {height}`
     - ❤️ `{relationship goal}`
   - **Floating "rose" like button**: circular, 56×56, white bg, red rose emoji/icon centered, positioned bottom-right overlapping the card edge (half on photo, half below), drop shadow.
4. **Bottom Navigation Bar** — white, rounded top corners (24px), 5 items, icon (24px) + label (11sp) stacked:
   - Home (house icon) — **active**: rose fill/tint
   - Date Now (play-circle icon)
   - Admirers (heart icon)
   - Chat (message-bubble icon)
   - Events (calendar icon)
   - Home indicator bar centered below nav (iOS style).

**Scroll behavior:** The card itself doesn't vertically scroll — it's a fixed swipe card. Tapping/dragging the card triggers the swipe-card interaction described in §1.6. Below the fold (after a swipe or on tap), a **Profile Detail** view can expand — see 2.1.1.

**Card data → API mapping** (`https://randomuser.me/api/?results=20`):
| UI field | API field |
|---|---|
| Photo | `results[i].picture.large` |
| Name | `results[i].name.first` (+ optionally last) |
| Age | `results[i].dob.age` |
| Location | `results[i].location.city`, `results[i].location.state` |
| "Distance away" | Not in API → generate deterministic pseudo-random 1–15 km per user (seeded by index) |
| Job title / height / relationship goal / match% / trust% / reply time | Not in API → generate from local pools of realistic values, seeded per-user index so they're stable across rebuilds |
| Online status dot | `results[i].login.uuid` hash → deterministic boolean |
| Verified badge | show if `results[i].registered.age` is even (arbitrary deterministic rule) — cosmetic only |

**States:**
- **Loading**: skeleton shimmer card (rounded rect placeholders for photo/badges/name) in place of stack.
- **Error**: centered illustration/icon + "Couldn't load profiles" + "Retry" button (rose, pill).
- **Empty** (after exhausting all 20): "You're all caught up 🎉 Check back later" card with a "Refresh" button.
- **Pull-to-refresh**: re-fetch the 20 users, reset stack index to 0.

#### 2.1.1 Profile Detail (expanded on scroll/tap — same Home tab)
Scrollable content that appears once the user scrolls the card, structured as:
1. Sticky-ish shrinking photo header (same photo, badges, name/meta as card — becomes a shorter banner ~230px as you scroll).
2. White content sheet with `radius 20` top corners overlapping the photo, containing:
   - Badge row repeated (`92% Match · 98% Trust · ~5m Replies`) — small pill row, white bg, subtle border.
   - **ABOUT** eyebrow (red, 11sp uppercase) + paragraph body text.
   - Small circular rose "like this section" button floats right of each content block (used to compliment specific sections).
   - **THE BASICS** eyebrow + white card containing label/value rows (icon + label left, bold value + grey sub-value right), divided by hairlines:
     - Age — "21 years old" / "19 Feb 1999"
     - Height — "5'5" (165cm)"
     - Lives in — "Koregaon Park" / "Pune, Maharashtra"
     - Love language — "Compliment" / "Words of affirmation"
     - Religion — "Hindu–Marathi"
     - Interested in — "Women · Dating"
     - Zodiac — "Scorpio" / "Loyal · Passionate · Intuitive"
     - Mother tongue — "Marathi"
     - Communication style — "Phone calls over texts"
   - **Video intro** card: 16:9 video thumbnail, rounded 20px, centered white circular play button, duration chip bottom-left ("Video intro · 0:28").
   - **CAREER** block: Education, Work as, Work style, Ambition level rows (same row style as Basics).
   - **HER BIG DREAM** eyebrow + paragraph.
   - More photo blocks interspersed with quote cards:
     - "My simple pleasures…" quote card (white, rounded, red eyebrow + bold text + small rose icon)
     - **INTERESTS & HOBBIES** eyebrow + wrap of pill chips with icon+label (Travel ✈️, Coffee ☕, Trekking ⛰️, Books 📖, Yoga 🧘, Indie music 🎵, Cooking ❤️, Photography 📷)
     - **LIFESTYLE** block: Diet, Drinking rows.
     - Pink/rose gradient quote card: italic paragraph, white text over rose gradient bg.
     - "We'll get along if…" quote card.
   All content-block photos and quote cards have a small circular rose "compliment" button anchored to their right edge, ~40% down, overlapping the boundary between image and next block.

### 2.2 Compliment / Comment Bottom Sheet
Triggered by tapping the rose button on the card or a content-block photo.
- Modal bottom sheet, `radius 24` top corners, cream bg (`#FBF6F0`), drag handle (36×4 grey bar) centered top.
- Header: small grey eyebrow ("COMPLIMENTING") + bold black title = name of the section being complimented ("Prompt" / "About" / etc).
- Stat row: `💬 3 comments   🌹 2 roses   🪙 5,258 balance` — grey 13sp, icons colored.
- Multiline text input, rounded 16px, placeholder "Write a sweet compliment…", right-aligned pill button "💡 Try" (opens Compliment Ideas screen) inside the field top-right.
- Two pill toggles side-by-side: "🌹 Rose" (selected = rose bg, white check) and "🎁 Select Gift" (white bg, border).
- Char counter bottom-right, e.g. "0/140".
- Bottom row: circular "Like" button (heart icon, outlined rose) + large pill primary button "Send Compliment" (disabled state = light pink, enabled/filled = solid rose gradient, label switches to "Send 🌹 + 💬" once a compliment is chosen).
- On send: sheet dismisses, toast appears over the card: "🌹 Rose + 💬 Comment sent! ✨ Opening chat…", then auto-navigates to the Chat conversation screen for that user after ~1.5s.

### 2.3 Compliment Ideas (full screen, pushed from the "Try" pill)
- Header: back chevron (top-left, circular white button) over a soft pink→lavender gradient banner.
- Centered speech-bubble icon (outline, black) + "Compliment Ideas" (h1) + subtitle "pick one to make a great first impression" (grey, centered).
- Horizontal scrollable filter pill row: Sweet / Playful / Admiring / Flirty / Fire… — selected pill = solid rose bg + white text; others = light pink/white outline + dark text.
- Vertical list of suggestion cards (white, rounded 16px, 1px border, padding 16, black 14sp text) — tapping one selects it (border turns rose + small rose check-circle appears top-right of the card).
- Sticky bottom button: "Use this compliment" — full-width pill, solid rose, white bold text (enabled only once a card is selected); returns to the Compliment sheet with the text pre-filled.

### 2.4 Chat / Conversation Screen
- Header bar (white): back chevron, small circular avatar (36px) + online-status green dot, name + "PLATINUM" badge (small dark pill, gold text) on one line, "● Online" grey caption below; right side: phone icon, video icon, kebab menu icon — all circular 36px buttons.
- **Relationship Progress** block: eyebrow label left / "LEVEL 5" rose bold label right; thin rounded progress bar (track `#F0DDE2`, fill gradient rose, ~65% filled); below it a small pill note "🏅 Milestone reached: Premium Badge unlocked" (rose text).
- Horizontal tab/segmented row: "🎁 Gifts 12" (selected = rose filled pill), "💬 Compliments", "🎟 Date Invites …" — scrollable if overflow.
- Scrollable message list on `bg.page` cream:
  - System/info bubble: light blue rounded rect, small shield icon, grey text ("Meet at the venue - your exact location stays private...").
  - **Date/location card**: white rounded 16 card with map-pin illustration placeholder, location name row (📍 Blue Tokai), two buttons side by side "Add to calendar" (solid rose) / "Get directions" (white outline).
  - Centered grey pill date divider: "TODAY".
  - Small centered grey caption: "You reacted to Aanya's About".
  - **Outgoing text bubble**: right-aligned, rose-gradient bg, white text, rounded 18 (tail corner sharper), timestamp + double-check read receipt below-right in white/70%, small circular avatar at the very bottom-right of the bubble.
  - **Rose-gift receipt card**: white rounded card, rose thumbnail icon left, "Rose" bold + "🪙 10 coins" grey, "SENT" grey caption pill right, italic caption below ("A little something to brighten your day 🌹").
- Bottom input bar (white, safe-area padded): "+" circular button, image/gallery icon, rounded pill text field "Message Aanya…" with mic icon inside right, circular send button (rose gradient, paper-plane icon, disabled/grey when empty).

### 2.5 Messages List (Chat tab)
- Header: "Messages" (h1, left) + settings gear icon button (right).
- Search bar: white rounded pill, grey magnifier icon + "Search matches or messages" placeholder.
- **New Matches** row: eyebrow "NEW MATCHES" left / "See all →" rose link right; horizontal scroll of circular avatars (56px, rose gradient ring border) with small badge chips top-right on some (e.g. "NEW" green pill, unread-count pill), name caption below each.
- Filter pill row: All / Unread / Online / Nearby / Date… — selected = solid dark/black pill white text, others = white outline.
- Vertical conversation list, each row:
  - Circular avatar 52px with small green online dot bottom-right if online.
  - Name + age bold, inline match% pill badge (light rose bg, rose text, e.g. "92% Match").
  - Last message preview (grey, truncated) OR "Typing…" in rose italic when active.
  - Right-aligned: relative timestamp (grey caption) + optional unread-count red circular badge.
  - Below the row: a thin gamified progress bar with a caption to the right (e.g. "🎁 Gift unlocked", "5/25 · Deadline 14h ⏰", "22/25 for Silver Ring") — track light grey, fill rose/red gradient.
  - Divider hairline between rows.
- Bottom nav present (Chat tab active).

### 2.6 Notifications Screen
- Header: back chevron + "Notifications" (h1) + "9 new updates" grey caption underneath; "Mark all read" rose link top-right.
- Filter pill row: "All 56" (selected = solid black pill, white text + grey count bubble), Likes & roses, Matches, Gifts, Date… (white outline pills).
- Section label "TODAY" (grey eyebrow, uppercase).
- Notification cards (white, rounded 16, padding 12, 8px gap between cards):
  - Circular avatar 44px (small emoji-reaction badge overlapping bottom-right, e.g. 🌹/💬/✅).
  - Bold name + regular rest of sentence ("Dev sent you a Rose", "It's a match with Aanya, 25").
  - Italic grey quoted snippet line where relevant.
  - Relative time, grey, small.
  - Small rose unread-dot top-right of card when unread.
  - Optional pill action button below text: "View profile" / "Send a message" / "Open chat" — solid rose, compact pill.
  - Special "date approved" card uses a calendar icon-chip instead of avatar.

### 2.7 Date Now Screen
- Header: "Date Now" (h1, two-tone: "Date" black + "Now" rose) left; "📅 My Plans 2" pill button (rose gradient, white text, white count badge) right.
- Segmented row: Today / Tomorrow / Weekend — pill buttons, selected = rose outline + rose text on light pink bg, others = white bg grey text.
- Empty state (as shown first in video): fully blank cream canvas below the tabs (before a plan loads) — represents a loading/empty moment.
- **Date Card** (once populated): large rounded-24 card, full-bleed background photo (venue/food), top-left green "● Live · {Venue name}" pill over scrim, top-left second row small pill "↑ 3.4 km away"; bottom content over gradient scrim:
  - Row of 3 chips: "📅 TODAY" (rose solid), "🕗 8:30 PM" (dark translucent), "👥 Dinner" (dark translucent).
  - Title bold white 20sp ("Pasta & Honest Chats").
  - Subtitle grey/white-70 with trailing emoji.
  - Row of 3 info chips (dark translucent pills): "💗 88% match", "☕ Just 1", "🪙 I'll pay".
  - Small flag/report icon top-right of the info-chip row.
  - Bottom user strip: white/translucent rounded card containing avatar 40px + verified check, "{Name}, {age} ✓" bold, "she/her · Foodie" grey caption, "Profile →" rose link right.
- Bottom action bar (outside the card, page level): "✕ Skip" (white outline pill, left, ~35% width) + "📅 Request Date" (solid rose gradient pill, right, ~60% width).
- Bottom nav present (Date Now tab active, rose tint).

### 2.8 Admirers Screen (UI only — not shown explicitly in video; built consistent with app style)
- Header: "Admirers" (h1) + subtitle "People who liked you" grey caption.
- Filter pills: All / New / Roses sent — same style as other filter rows.
- Grid of 2 columns, cards `radius 20`, photo top (blurred/locked overlay with a lock icon + "Upgrade to see" unless matched), name+age + match% badge bottom, small rose/heart quick-action button bottom-right corner of each card.
- Bottom nav present (Admirers tab active).

### 2.9 Events Screen (UI only — not shown explicitly in video; built consistent with app style)
- Header: "Events" (h1) + right calendar/filter icon button.
- Horizontal date-strip selector (chips: today + next 6 days).
- Vertical list of event cards: image banner top (rounded 20 top corners), date badge chip overlapping top-left of image, content below (title bold, location + time meta row with icons, attendee-avatar stack + "+N going" caption, "Join" pill button rose outline).
- Bottom nav present (Events tab active).

### 2.10 Side Menu (Hamburger — UI only, not opened in video; built consistent with app style)
- Slide-in drawer from left, cream bg, width ~80% of screen, rounded right edge, dark scrim over rest of screen.
- Top: user's own avatar (64px) + name + "Edit profile" rose link.
- List of menu rows (icon + label + chevron): My Profile, Boosts & Coins, Premium/Subscription, Preferences, Privacy & Safety, Help & Support, Settings, Logout (red text).
- Divider between "core" items and "Logout".

---

## 3. Bottom Navigation — Reused Across All Screens

Fixed 5-tab bar, white bg, rounded top corners (24px), height ~74px + safe-area. Icons 24px outline style, switch to filled/rose-tinted when active; label 11sp medium below icon, 4px gap. Home-indicator bar (134×5px, dark, rounded, centered, 6px from bottom) drawn beneath the nav to mimic iOS chrome (only needed if the app is meant to mimic notch device chrome — otherwise omit and let the OS draw it).

| Index | Icon | Label |
|---|---|---|
| 0 | house | Home |
| 1 | play-circle | Date Now |
| 2 | heart | Admirers |
| 3 | message-circle | Chat |
| 4 | calendar | Events |

---

## 4. Notes for Implementation (Flutter)

- Use `Stack` + `Positioned`/`Draggable`/`GestureDetector` with `Transform.translate` + `Transform.rotate` for the swipe-card mechanic (or the `flutter_card_swiper` / hand-rolled Dear-ImGui-style pan gesture — hand-roll recommended for exact control over rotation/threshold behavior seen in the video).
- Use `CachedNetworkImage` for `randomuser.me` photos with a shimmer placeholder (`shimmer` package) for the Loading state.
- BLoC: `HomeFeedBloc` (fetch/paginate/refresh 20 users, expose Loading/Loaded/Error/Empty states), `CardStackCubit` (current index, swipe direction, undo stack), `ComplimentCubit` (sheet open/close, selected chip, char count).
- Deterministic "fake" fields (distance, job, match%, trust%, reply time, tags) should be derived via a seeded `Random(user.login.uuid.hashCode)` so the same user always renders the same fake stats — avoids jarring rebuild flicker.
- Reusable widgets: `ProfilePhotoCard`, `BadgeChip`, `SectionEyebrow`, `DetailRow` (icon/label/value), `PillButton`, `PrimaryGradientButton`, `AppBottomNav`, `ComplimentSheet`, `MessageBubble`, `ConversationTile`, `NotificationTile`, `DateCard`.