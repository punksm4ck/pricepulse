# Changelog

All notable changes to PricePulse are documented here.

---

## [1.3.0] — 2026-03-17

### Added
- **Search history panel** — persists across sessions via `localStorage`. Appears above results after the first search, showing up to 20 recent queries with timestamps, best retailer found, and condition.
- **Price change tracking** — every rescan compares the new best total against the previous scan's best total, displaying a color-coded delta pill:
  - 🟢 `▼ $X.XX` — price dropped (green)
  - 🔴 `▲ $X.XX` — price increased (red)
  - ⚫ `= Same as last scan` — no change detected
  - ⬜ `First scan` — no previous data yet
- **Best Deal banner delta** — after a rescan the banner also shows the price change vs the previous scan inline.
- **One-click rescan** — clicking any history row re-runs the full AI search for that query, updates all prices, and immediately refreshes the delta display.
- **Desktop launcher button** — header button that downloads an install/remove shell script to create or delete a `.desktop` entry in KDE/Gnome app menus and the desktop. Toggles dynamically between "Create Desktop Launcher" (neutral) and "Remove Desktop Launcher" (green → turns red on hover as a warning).
- **Custom app icon** — all card thumbnails and list-view items now display `/home/tsann/Pictures/OSIRIS_Icons/Pricepoint.png` with graceful emoji fallback if the file is not found.

### Fixed
- **`prevBestTotal` lost on rescan** — old code removed the history entry before reading its `bestTotal`, discarding the previous price. Now reads and preserves `prevBestTotal` before removing the stale entry.
- **History panel invisible** — panel was between the hero section and the sticky filters bar, getting collapsed. Moved inside the `#res` results area where it renders correctly above all results content.
- **`var(--mono)` CSS typo** — undefined CSS variable on the strikethrough previous-price text. Fixed to `var(--mo)`.
- **`↻ Rescan` label always visible** — now hidden until hover for a cleaner look.

### Changed
- History panel now sits inside `#res` at full results width, matching the layout of the chart and table sections.
- `addToHistory()` reads the old entry's `bestTotal` as `prevBestTotal` before removing it — delta logic is now fully self-contained.
- `rescanHistory()` simplified — removed redundant post-scan patching that is no longer needed.

---

## [1.2.0] — 2026-03-17

### Fixed
- **Tags crash** (`tags.map is not a function`) — AI occasionally returned `tags` as a string. Added full type normalization handling strings, JSON-encoded strings, null, and missing values.
- **Missing results** — filter `item_price > 0` was dropping valid low-priced items. Now only excludes items where `item_price === 0` AND `in_stock === false`.
- **Craigslist 404** — `craigslist.org/search/sss` doesn't support nationwide search. Switched to `searchcraigslist.org`.
- **SearchTempest ZIP error** — intermediate fix required a ZIP code. Replaced with `searchcraigslist.org`.

### Changed
- Primary model switched from `compound-beta` to `llama-3.3-70b-versatile`.
- All prices sanitized through `parsePrice()` — strips `$`, commas, spaces.
- `was_price` only shown when strictly greater than `item_price`.
- System prompt explicitly forbids string prices and string tags.

---

## [1.1.0] — 2026-03-17

### Added
- Real deep-link search URLs for all 12 retailers.
- Groq compound-beta as primary model (live web search).
- Fallback to `llama-3.3-70b-versatile` if compound-beta unavailable.
- Onboarding screen with API key setup and "Why Groq over Perplexity" explanation.
- Settings modal for updating API key.
- API connection status indicator in header.
- Retailer scan animation during loading.
- Smart error handling for 401, 429, and model errors.

### Changed
- Out-of-stock items excluded from ranking.
- All 12 retailer deep-links audited and verified.

---

## [1.0.0] — 2026-03-17

### Initial Release
- Single-file HTML app, zero dependencies, no build step.
- 12 retailers: Amazon, Walmart, Target, eBay, AliExpress, Best Buy, FB Marketplace, Craigslist, Costco, Newegg, Home Depot, Etsy.
- Grid, list, and table views.
- Price bar chart, Best Deal banner, retailer filters, sort options.
- Save/star items within session.
- Quick search chips for popular products.
- Groq API integration with structured JSON output.
- Dark UI — Syne + DM Mono + DM Sans typography.
