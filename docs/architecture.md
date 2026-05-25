# PricePulse — Architecture Notes

## Overview

PricePulse is a zero-dependency, single-file HTML application. There is no build step, no server, no package manager. The entire app ships as one `.html` file.

---

## Data Flow

```
[User Search Input]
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
  The AI returns a JSON array of 12 retailer objects.
  Raw output may contain type errors:
    - prices as strings ("$29.99") instead of numbers (29.99)
    - tags as strings instead of arrays
    - missing fields
       │
       ▼
[normalize(r) — Data Sanitization]
  Called on every item before storage:
  - parsePrice() strips $, commas, converts to float
  - tags always coerced to string[]
  - was_price validated > item_price
  - in_stock defaults true
  - all fields guaranteed to exist with sensible defaults
       │
       ▼
[allRes[] — Normalized Data Store]
  Array of 12 retailer result objects, each with:
  - All original AI fields (sanitized)
  - retailer_name, emoji (from RETS config)
  - search_url (built from query + retailer URL template)
       │
       ▼
[applyFilt() — Filter + Sort]
  Reads: afilt (retailer), freeOnly, sort select value
  Writes: filtered[] (subset of allRes)
  Excludes: items where item_price===0 AND in_stock===false
       │
       ▼
[Render Functions]
  renderBanner() → best deal highlight
  renderChart()  → price bar chart (sorted by total)
  renderTable()  → full comparison table with shop links
  renderGrid()   → card grid (default view)
  renderList()   → compact list view
```

---

## Retailer URL System

Each retailer in `const RETS` has a `search` function:

```javascript
{ id: 'amazon', search: q => `https://www.amazon.com/s?k=${encodeURIComponent(q)}` }
```

These are called during `normalize()` so every result object carries its own `search_url`. This means:

- The URL is always built from the **original query string** (not the AI-generated product name)
- Deep links work even if the AI slightly rephrases the product name
- URLs are never stored in AI output — only computed locally

### Craigslist Special Case

Craigslist has no single national search URL. `craigslist.org` is region-based — each city has its own subdomain. We use `searchcraigslist.org` which aggregates all Craigslist listings nationwide via a simple `?q=` parameter.

---

## Data Normalization

The `normalize(r)` function is defensive against all observed AI output failures:

```javascript
// Tags: handle string, JSON string, comma-separated, null, missing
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

## API Key Security

- The Groq API key is stored in `localStorage` under key `pp_key`
- It is read client-side and sent **directly** to `api.groq.com` — it never passes through any intermediate server
- The app has no backend whatsoever
- Users can clear the key at any time via Settings → remove and save

---

## Error Handling

| Error | Detection | Response |
|-------|-----------|----------|
| Invalid API key | HTTP 401 or "invalid api key" in message | Prompt user to update key |
| Rate limit | HTTP 429 | "Wait ~1 minute" message |
| No JSON in response | `indexOf('[') === -1` | "No JSON found, try again" |
| Malformed JSON | `JSON.parse` throws | Caught, error shown |
| Network error | `fetch` rejects | Generic error message |

---

## Rendering

All rendering is pure DOM string concatenation — no virtual DOM, no reactive framework. Each render function builds an HTML string and sets `innerHTML`. This is intentional: the app is simple enough that framework overhead would be pure cost.

Animation is CSS-only (`@keyframes fu`) with staggered `animation-delay` on cards to create a progressive reveal effect.
