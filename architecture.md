# PricePulse — Architecture Notes

## Overview

PricePulse is a zero-dependency, single-file HTML application. There is no build step, no server, no package manager. The entire app ships as one `.html` file.

---

## Full Data Flow

```
[User Search Input]  ──or──  [History Row Click → rescanHistory(idx)]
         │
         ▼
[Groq API Request]
  POST https://api.groq.com/openai/v1/chat/completions
  Model: llama-3.3-70b-versatile
  System prompt: structured price comparison task
  User message: product query string
         │
         ▼
[Raw JSON Response]
  AI returns a JSON array of 12 retailer objects.
  Raw output may contain type errors:
    - prices as strings ("$29.99") instead of numbers
    - tags as a plain string instead of an array
    - missing or null fields
         │
         ▼
[normalize(r) — Data Sanitization]
  Called on every item before storage:
  - parsePrice() strips $, commas, spaces; converts to float
  - tags coerced to string[] regardless of input type
  - was_price validated strictly > item_price (else null)
  - in_stock defaults true unless explicitly false
  - search_url computed from RETS config (never from AI output)
  - all fields guaranteed to exist with sensible defaults
         │
         ▼
[allRes[] — Normalized Result Store]
  Array of up to 12 retailer objects, each with:
  - All sanitized AI fields
  - retailer_name, emoji, shop_label (from RETS config)
  - search_url (built from original query string)
         │
         ├──────────────────────────────────────┐
         ▼                                      ▼
[addToHistory(query, allRes)]          [applyFilt() → filtered[]]
  Reads existing entry's bestTotal        Reads: afilt, freeOnly,
  as prevBestTotal before removing        sort select value
  Saves new entry to searchHistory[]      Excludes: price=0 AND
  Persists to localStorage                in_stock=false
  Calls renderHistory()                        │
         │                                     ▼
         ▼                             [Render Functions]
[renderHistory()]                        renderBanner() — best deal
  Builds history panel HTML               + price delta vs prevBestTotal
  Shows price delta pills                renderChart()  — bar chart
  "First scan" / ▼ / ▲ / =             renderTable()  — comparison table
                                         renderGrid()   — card grid
                                         renderList()   — list view
```

---

## Search History System

### Data Model

Each history entry stored in `localStorage['pp_history']`:

```javascript
{
  query:         "Sony WH-1000XM5",
  timestamp:     1710698400000,       // Unix ms
  bestTotal:     249.99,              // lowest total from this scan
  bestRetailer:  "Best Buy",
  bestCondition: "New",
  prevBestTotal: 279.99,             // only present after a rescan
  results: [                          // lightweight snapshot per retailer
    { retailer_id, retailer_name, item_price, shipping, total, condition, product_name }
  ]
}
```

### Delta Logic

```javascript
// In addToHistory():
const existing = searchHistory.find(h => h.query.toLowerCase() === q.toLowerCase());
const prevBestTotal = existing ? existing.bestTotal : undefined;
// Remove old entry, prepend new one
if (prevBestTotal !== undefined) newEntry.prevBestTotal = prevBestTotal;
```

The key insight: `prevBestTotal` is read **before** the old entry is removed. Earlier versions read it after, losing the data. The history always stores at most one entry per unique query (case-insensitive), with `prevBestTotal` carrying forward the last known price.

### Price Delta Rendering

```
curr < prev  →  dir='down'  →  green pill  ▼ $X.XX
curr > prev  →  dir='up'    →  red pill    ▲ $X.XX
curr = prev  →  dir='same'  →  grey pill   = Same as last scan
no prevBestTotal             →  white pill  First scan
```

Delta also appears in the Best Deal banner after a rescan:

```javascript
// In renderBanner():
const prev = searchHistory.find(h =>
  h.query.toLowerCase() === query.toLowerCase() && h.prevBestTotal !== undefined
);
```

---

## Retailer URL System

Each retailer in `const RETS` has a `search` function that builds a deep-link URL:

```javascript
{ id: 'amazon', search: q => `https://www.amazon.com/s?k=${encodeURIComponent(q)}` }
```

These are called during `normalize()` so every result object carries its own `search_url`. This means:

- URLs are built from the **original query string** — not the AI-generated product name
- Deep links work even if the AI slightly rephrases the product title
- URLs are never stored in AI output — computed entirely locally

### Craigslist Special Case

Craigslist has no single national search URL — it's region-based with city subdomains. We use `searchcraigslist.org` which aggregates all Craigslist listings nationwide via a simple `?q=` parameter with no ZIP code required.

---

## Desktop Launcher System

The "Create Desktop Launcher" button in the header generates and downloads a shell script that:

1. Writes a `.desktop` file to `~/.local/share/applications/pricepulse.desktop`
2. Optionally copies it to `~/Desktop/pricepulse.desktop`
3. Runs `update-desktop-database` to refresh the KDE/Gnome app menu
4. Points `Exec=` to the absolute path of `pricepulse.html` opened via `xdg-open`
5. Points `Icon=` to `/home/tsann/Pictures/OSIRIS_Icons/Pricepoint.png`

State is tracked in `localStorage['pp_launcher']` — `'1'` means installed. The button dynamically toggles label and color based on this value.

The `.desktop` file is never written directly from the browser (browsers can't write to arbitrary filesystem paths). Instead, a shell script is downloaded and the user runs it in their terminal — a one-liner.

---

## Data Normalization

The `normalize(r)` function is defensive against all observed AI output failures:

```javascript
// Tags: handle string, JSON-encoded string, comma-separated, null, missing
let tags = r.tags;
if (!Array.isArray(tags)) {
  if (typeof tags === 'string' && tags.trim()) {
    try { tags = JSON.parse(tags); }
    catch (_) { tags = tags.split(',').map(t => t.trim()).filter(Boolean); }
  } else { tags = []; }
}
tags = tags.filter(t => t != null).map(t => String(t).trim()).filter(Boolean).slice(0, 3);

// Prices: strip $, commas, spaces — default to 0
const parsePrice = v => {
  if (v === null || v === undefined || v === '') return 0;
  if (typeof v === 'number') return Math.max(0, Math.round(v * 100) / 100);
  const cleaned = String(v).replace(/[$,\s]/g, '');
  const n = parseFloat(cleaned);
  return isNaN(n) ? 0 : Math.max(0, Math.round(n * 100) / 100);
};
```

---

## localStorage Keys

| Key | Value | Purpose |
|-----|-------|---------|
| `pp_key` | Groq API key string | Authentication |
| `pp_history` | JSON array (max 20) | Search history + price tracking |
| `pp_launcher` | `'1'` or absent | Desktop launcher installed state |

---

## API Key Security

- Stored in `localStorage` under key `pp_key`
- Read client-side and sent **directly** to `api.groq.com` — never passes through any intermediate server
- The app has no backend whatsoever
- Cleared by removing the value in Settings modal

---

## Error Handling

| Error | Detection | Response |
|-------|-----------|----------|
| Invalid API key | HTTP 401 or "invalid api key" in message | Prompt user to update key |
| Rate limit | HTTP 429 | "Wait ~1 minute" message |
| No JSON in response | `indexOf('[') === -1` | "No JSON found, try again" |
| Malformed JSON | `JSON.parse` throws | Caught, error shown |
| Network error | `fetch` rejects | Generic error with retry prompt |
| Icon not found | `img onerror` | Falls back silently to emoji |

---

## Rendering

All rendering is pure DOM string concatenation — no virtual DOM, no reactive framework. Each render function builds an HTML string and sets `innerHTML`. This is intentional: the app is simple enough that framework overhead would be pure cost.

Animation is CSS-only (`@keyframes fu` for card entrance, `@keyframes scanline` for the history rescan sweep, `@keyframes blink` for loading dots) with staggered `animation-delay` on cards for a progressive reveal effect.
