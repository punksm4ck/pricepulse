# Contributing to PricePulse

Thanks for your interest in improving PricePulse! Since it's a single-file app with no build step, contributing is simple.

---

## 🐛 Reporting Bugs

Open a [GitHub Issue](../../issues/new) and include:

- What you searched for
- What you expected vs what happened (error message, screenshot)
- Your browser and OS
- Whether you're on the Groq free tier or paid

---

## 💡 Suggesting Features

Open an issue with the `enhancement` label. Good ideas include:

- Additional retailers
- Price alert notifications (browser Notification API)
- Export history to CSV
- Persistent saved items (currently session-only)
- Location-aware Craigslist search (using browser geolocation)
- Browser extension version
- Price history chart over time (multiple scans plotted)

---

## 🔧 Making Changes

No build step — just edit and open:

```bash
git clone https://github.com/punksm4ck/pricepulse.git
cd pricepulse

# Edit the single file
nano pricepulse.html   # or code, vim, gedit, etc.

# Test by opening in browser
xdg-open pricepulse.html
```

---

## 📐 Code Map

All code lives in `pricepulse.html`. Key sections:

| Section | What it does |
|---------|-------------|
| `const RETS = [...]` | Retailer config + deep-link URL builders |
| `function normalize(r)` | Type-safe data sanitization for all AI output |
| `const SYS_PROMPT` | The Groq system prompt — controls AI output format |
| `async function callGroq(q)` | Groq API call, JSON extraction, normalize pipeline |
| `function addToHistory(q, results)` | Saves search + preserves `prevBestTotal` for delta |
| `function renderHistory()` | Builds history panel HTML with delta pills |
| `async function rescanHistory(idx)` | Re-runs search for a history entry |
| `function renderAll()` | Calls applyFilt + all render functions + addToHistory |
| `function renderBanner()` | Best deal + price delta vs previous scan |
| `function renderGrid/List/Table/Chart()` | Results view renderers |
| `function applyFilt()` | Filter + sort logic → `filtered[]` |
| `function toggleLauncher()` | Downloads desktop launcher shell script |

---

## ➕ Adding a New Retailer

1. Add an entry to `const RETS`:
```javascript
{ id: 'newtailer', name: 'New Store', emoji: '🛍', search: q => `https://newstore.com/search?q=${e(q)}` }
```

2. Add CSS color classes (3 required):
```css
.rc-newtailer { color: #ff0000; }        /* text color */
.rd-newtailer { background: #ff0000; }   /* dot color */
.rp-newtailer { color: #ff0000; border-color: rgba(255,0,0,.3); background: rgba(255,0,0,.08); } /* pill */
```

3. Add a filter button in the filters bar HTML:
```html
<button class="fc" onclick="setF(this,'newtailer')">New Store</button>
```

4. Add the retailer to the ordered list in `SYS_PROMPT`.

5. Update `README.md` retailer table and `CHANGELOG.md`.

---

## ✏️ Editing the AI Prompt

The system prompt is `const SYS_PROMPT`. Rules when editing:

- Always end with explicit JSON-only instruction: `Return ONLY a raw JSON array — no markdown, no explanation`
- Specify all field types explicitly — the AI will produce strings for numbers if not told otherwise
- Keep `tags` described as `array of strings` — not a string
- Test with at least 3 different product types (electronics, household, niche) before committing

---

## 🗃️ Search History Format

Each entry in `localStorage['pp_history']`:

```javascript
{
  query: "Sony WH-1000XM5",
  timestamp: 1710698400000,      // Date.now() at search time
  bestTotal: 249.99,             // lowest item_price + shipping found
  bestRetailer: "Best Buy",
  bestCondition: "New",
  prevBestTotal: 279.99,         // only present after at least one rescan
  results: [                     // lightweight per-retailer snapshot
    { retailer_id, retailer_name, item_price, shipping, total, condition, product_name }
  ]
}
```

`prevBestTotal` is populated by `addToHistory()` — it reads the old entry's `bestTotal` before removing it, then attaches it to the new entry. Never set it manually in `rescanHistory()`.

---

## ✅ Pull Request Checklist

- [ ] Tested in Chrome/Firefox on Linux
- [ ] No console errors on search
- [ ] All 12 retailers return results
- [ ] Shop buttons open correct pre-searched pages
- [ ] History panel appears and tracks prices correctly on rescan
- [ ] `CHANGELOG.md` updated with version bump
- [ ] `README.md` updated if adding features
- [ ] `docs/architecture.md` updated if changing data flow

---

## 📝 Code Style

- Vanilla JS only — no frameworks, no npm
- Single `.html` file — keep it that way
- Minified variable names in JS (already done) — keep file size small
- CSS variables for all colors — never hardcode hex in component styles
- All prices through `parsePrice()` — never render raw AI number output directly
- All history writes through `addToHistory()` — never mutate `searchHistory[]` directly
