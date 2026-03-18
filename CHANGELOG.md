# Changelog

All notable changes to PricePulse are documented here.

---

## [1.2.0] — 2026-03-17

### Fixed
- **Tags crash** (`tags.map is not a function`) — AI occasionally returned `tags` as a comma-separated string instead of a JSON array. Added full type normalization that handles strings, JSON-encoded strings, null, and missing values.
- **Missing results** — filter `item_price > 0` was dropping valid low-priced results. Now only hides items explicitly marked unavailable (`item_price === 0` AND `in_stock === false`).
- **Craigslist 404** — `craigslist.org/search/sss` doesn't support nationwide search. Switched to `searchcraigslist.org` which searches all cities with a simple `?q=` parameter.
- **SearchTempest ZIP error** — intermediate fix attempt required a ZIP code parameter. Replaced with `searchcraigslist.org`.

### Changed
- **Primary model** switched from `compound-beta` to `llama-3.3-70b-versatile` — more reliable on the Groq free tier.
- All price values now pass through `parsePrice()` — strips `$`, commas, spaces; handles string prices gracefully.
- `was_price` validity enforced — only shown when strictly greater than `item_price`.
- System prompt tightened to explicitly prohibit string prices and string tags at the source.

---

## [1.1.0] — 2026-03-17

### Added
- **Real deep-link search URLs** for all 12 retailers — every "Shop" button now opens a pre-searched results page.
- **Groq compound-beta** as primary model for live web search capability.
- Fallback to `llama-3.3-70b-versatile` if compound-beta is unavailable.
- Onboarding screen with API key setup, feature overview, and "Why Groq over Perplexity" explanation.
- Settings modal accessible from the header for updating API key.
- API connection status indicator in the header.
- Retailer scan animation during loading.
- Smart error handling for 401 (bad key), 429 (rate limit), and model errors.

### Changed
- Out-of-stock items (price=0, in_stock=false) excluded from ranking.
- Retailer deep links audited and verified for all 12 stores.

---

## [1.0.0] — 2026-03-17

### Initial Release
- Single-file HTML app with no backend or build step required.
- 12 retailers: Amazon, Walmart, Target, eBay, AliExpress, Best Buy, FB Marketplace, Craigslist, Costco, Newegg, Home Depot, Etsy.
- Grid, list, and table views.
- Price bar chart showing all retailers ranked visually.
- Best Deal banner with savings vs. average.
- Filter by retailer, free shipping only.
- Sort by total, item price, shipping, discount, retailer A→Z.
- Save/star items within session.
- Quick search chips for popular products.
- Groq API integration with structured JSON output.
- Dark UI with Syne + DM Mono + DM Sans typography.
