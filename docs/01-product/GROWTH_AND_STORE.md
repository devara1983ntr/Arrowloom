# Growth, Ratings and Store Listing

High ratings, downloads and virality are **goals**, never guarantees.

## Differentiators
1. Trustworthy taps: an ambiguous tap never costs a heart.
2. No ads, no purchases, fully offline.
3. Original picture-shaped collections.
4. Later candidate, not in V1: a share card of a solved board.

## Listing draft
All listing text is **Proposed** and may be published only when true of the finished build.

- **Title (30 of 30 characters):** Arrowloom: Arrow Escape Puzzle. Name clearance is open (D-08).
- **Short description (under 80):** Tap arrows free in the right order. Calm offline logic puzzle, no ads.
- **Full description:**

> Clear a board of winding arrows, one tap at a time. An arrow leaves only when the way ahead of its head is clear, so look before you tap.
>
> Three hearts per level. Free hints. Restart whenever you like. Zoom and pan on large boards. A new daily puzzle with a streak. Light and dark themes.
>
> Works fully offline. No account, no ads, no in-app purchases. Every level is checked by software to be solvable.

- **Search words:** Play's text fields are name and descriptions, so use natural phrases there: arrow puzzle, arrow escape, logic puzzle, brain teaser, offline puzzle. No keyword stuffing.
- **Icon direction:** one bent arrow leaving a rounded square, accent on dark, readable at 48 px; no text; compared against the icons in [research](RESEARCH.md#comparable-games) to avoid similarity.
- **Screenshots (real captures, 1080x1920):** 1 first tap, "Tap a free arrow"; 2 large shaped board; 3 hint; 4 daily calendar; 5 dark theme.
- **Localization:** English first. Hindi next: translate the strings table and listing, have a fluent reviewer check them, test Devanagari line height and truncation with Noto Sans Devanagari, then add the Hindi listing. No machine translation is shipped unreviewed.

## Sharing concept (not in V1)
A card with date, stars and hint count and no board image or solution, so nothing is spoiled.

## Retention without dark patterns
Daily puzzle, streak with no punishment notifications, monthly collection, personal best.

## Ratings
Never buy, fake or reward reviews. V1 has no in-app review prompt. The [In-App Review API](https://developer.android.com/guide/playcore/in-app-review) needs Android 5.0 or higher with the Play Store, the Play review library 1.8.0 or higher, and [testing needs the app on a Play test track or internal app sharing](https://developer.android.com/guide/playcore/in-app-review/test). Godot has to reach that library through an Android plugin, which also means a Gradle build. Display is limited by a Play quota and must not be tied to a button.

## Launch steps
1. Closed test with more than 12 testers (buffer for dropouts).
2. Fix every crash and tap complaint.
3. Share short real gameplay clips.
4. Read reviews weekly and publish fixes.

## Measurement
No analytics SDK. Use Play Console vitals, ratings and tester notes.
