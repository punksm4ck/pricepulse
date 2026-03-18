# Contributing to PricePulse

Thanks for your interest in improving PricePulse! Since it's a single-file app with no build step, contributing is straightforward.

---

## 🐛 Reporting Bugs

Open a [GitHub Issue](../../issues/new) and include:

- What you searched for
- What you expected to happen
- What actually happened (error message, screenshot)
- Your browser and OS
- Whether you're on the Groq free tier or paid

---

## 💡 Suggesting Features

Open an issue with the `enhancement` label. Good ideas include:

- Additional retailers
- Price history / tracking
- Browser extension version
- Export to CSV/spreadsheet
- Price alert notifications (via browser Notification API)
- Location-aware Craigslist search

---

## 🔧 Making Changes

Since there's no build step, editing is simple:

```bash
git clone https://github.com/YOUR_USERNAME/pricepulse.git
cd pricepulse

# Edit the single file
nano pricepulse.html   # or your preferred editor

# Test by opening in browser
xdg-open pricepulse.html
```

### File Structure

All code lives in `pricepulse.html`:

| Section | Location in file |
|---------|-----------------|
| CSS styles | Inside `<style>` tag |
| Retailer config + search URLs | `const RETS = [...]` |
| Data normalizer | `function normalize(r)` |
| Groq API call | `async function callGroq(q)` |
| Render functions | `renderGrid()`, `renderList()`, `renderTable()`, etc. |
| Filter/sort logic | `function applyFilt()` |

### Adding a New Retailer

1. Add an entry to `const RETS` array with `id`, `name`, `emoji`, and `search` URL builder
2. Add CSS color classes: `.rc-RETAILERID` (text color) and `.rd-RETAILERID` (dot color) and `.rp-RETAILERID` (pill styles)
3. Add a filter button in the filters bar HTML
4. Update the system prompt to include the new retailer in the ordered list
5. Update `README.md` retailer table

### Updating the AI Prompt

The system prompt is in `const SYS_PROMPT`. When editing:

- Always end with `Return ONLY a raw JSON array — no markdown, no explanation`
- Specify all field types explicitly to prevent type coercion bugs
- Test with at least 3 different product searches before committing

---

## ✅ Pull Request Checklist

- [ ] Tested in Chrome/Firefox on Linux
- [ ] No console errors on search
- [ ] All 12 retailers return results
- [ ] Shop buttons open correct search pages
- [ ] CHANGELOG.md updated
- [ ] README.md updated if adding features

---

## 📝 Code Style

- Vanilla JS only — no frameworks, no npm
- Keep the entire app in a single `.html` file
- Minify variable names in JS (as already done) to keep file size small
- CSS variables for all colors — never hardcode hex values in component styles
- All prices through `parsePrice()` — never render raw AI output directly
