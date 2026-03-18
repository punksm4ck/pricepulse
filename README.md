# 💸 PricePulse

> **AI-powered price comparison across 12 major retailers — sorted by total cost including shipping.**

[![License: MIT](https://img.shields.io/badge/License-MIT-7c6dfa.svg)](LICENSE)
[![Powered by Groq](https://img.shields.io/badge/Powered%20by-Groq%20AI-34d399.svg)](https://groq.com)
[![Model](https://img.shields.io/badge/Model-llama--3.3--70b--versatile-a78bfa.svg)](https://console.groq.com/docs/models)
[![Single File App](https://img.shields.io/badge/App-Single%20HTML%20File-fbbf24.svg)]()
[![No Backend](https://img.shields.io/badge/Backend-None%20Required-60a5fa.svg)]()

PricePulse is a fully self-contained single-file HTML app that searches for real product prices across **12 major retailers** simultaneously, ranks them by **total cost (item + shipping)**, and links you directly to live search results pages on each store.

---

## ✨ Features

- 🌐 **12 retailers covered** — Amazon, Walmart, Target, eBay, AliExpress, Best Buy, FB Marketplace, Craigslist, Costco, Newegg, Home Depot, Etsy
- 📦 **True total cost ranking** — item price + shipping sorted lowest first
- 🔗 **Real deep-link search results** — every "Shop" button opens a pre-searched results page on that retailer, not just a homepage
- 🤖 **Groq AI powered** — uses `llama-3.3-70b-versatile` via the Groq API (free tier, no credit card)
- 🔒 **100% client-side** — no backend, no server, no data collection. Your API key lives only in your browser's `localStorage`
- 📊 **Multiple views** — Grid cards, list view, sortable comparison table, price bar chart
- 🎯 **Filters** — by retailer, free shipping only, sort by total/item price/discount
- 🏆 **Best Deal banner** — highlights the winner and how much you save vs. average
- ⭐ **Save items** — star any result to track it across searches
- 🌑 **Dark mode** — sleek dark UI, no light mode to hurt your eyes

---

## 🚀 Quick Start

### Option 1 — Just open it (no install needed)

```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/pricepulse.git
cd pricepulse

# Open the app directly in your browser
xdg-open pricepulse.html        # Linux
open pricepulse.html            # macOS
start pricepulse.html           # Windows
```

### Option 2 — Download the single file

Download [`pricepulse.html`](pricepulse.html) and double-click it. That's it.

---

## 🔑 API Key Setup

PricePulse uses the **Groq API** — free tier, no credit card required.

1. Go to [console.groq.com/keys](https://console.groq.com/keys)
2. Sign up with your email (no credit card needed)
3. Create a new API key
4. Paste it into the PricePulse onboarding screen when you first open the app

> Your key is stored only in your browser's `localStorage`. It is never sent to any server except Groq's API directly.

---

## 📋 Retailer Coverage

| # | Retailer | Link Type | Notes |
|---|----------|-----------|-------|
| 1 | **Amazon** | Search results | Prime eligibility noted |
| 2 | **Walmart** | Search results | Pickup + delivery |
| 3 | **Target** | Search results | In-store availability |
| 4 | **eBay** | Search results | New + used listings |
| 5 | **AliExpress** | Search results | Lowest price, longer shipping |
| 6 | **Best Buy** | Search results | Geek Squad eligible |
| 7 | **FB Marketplace** | Search results | Local + shipped listings |
| 8 | **Craigslist** | Nationwide search | Via searchcraigslist.org — all cities |
| 9 | **Costco** | Search results | Membership pricing |
| 10 | **Newegg** | Search results | Great for electronics |
| 11 | **Home Depot** | Search results | Tools, home improvement |
| 12 | **Etsy** | Search results | Handmade, vintage, unique items |

---

## 🛠️ How It Works

```
User searches "Sony WH-1000XM5"
         │
         ▼
Groq API call (llama-3.3-70b-versatile)
  → AI researches prices across all 12 retailers
  → Returns structured JSON with prices, shipping, conditions
         │
         ▼
PricePulse normalizes + validates all data
  → Coerces types (handles string prices, malformed tags, etc.)
  → Calculates total cost (item + shipping)
  → Sorts by lowest total
         │
         ▼
Results rendered with deep-link shop URLs
  → Every "Shop" button = real search results page
  → Bar chart, comparison table, grid/list views
```

---

## 📁 Project Structure

```
pricepulse/
├── pricepulse.html       ← The entire app (single file, zero dependencies)
├── README.md             ← This file
├── CHANGELOG.md          ← Version history
├── CONTRIBUTING.md       ← How to contribute
├── LICENSE               ← MIT License
├── .gitignore            ← Git ignore rules
└── docs/
    └── screenshot.png    ← App screenshot (add your own)
```

---

## 🤝 Why Groq Instead of Perplexity?

We evaluated several AI providers:

| Provider | Free Tier | Credit Card Required | Real-time Web |
|----------|-----------|---------------------|---------------|
| **Groq** ✅ | 14,400 req/day | ❌ No | Via model knowledge |
| Perplexity | ❌ None | ✅ Yes | ✅ Yes |
| OpenAI | Limited | ✅ Yes | Paid add-on |

Groq wins on accessibility — sign up with just an email and start searching immediately.

---

## 🧩 Tech Stack

| Layer | Technology |
|-------|-----------|
| UI | Vanilla HTML/CSS/JS — zero frameworks |
| Fonts | Google Fonts (Syne, DM Mono, DM Sans) |
| AI | Groq API — `llama-3.3-70b-versatile` |
| Storage | Browser `localStorage` (API key only) |
| Backend | None |
| Dependencies | None (no npm, no build step) |

---

## ⚠️ Disclaimer

PricePulse uses AI to research and synthesize price information. Results are based on the AI model's knowledge and may not reflect real-time prices, flash sales, or regional variations. **Always verify the final price on the retailer's website before purchasing.**

---

## 📄 License

MIT — see [LICENSE](LICENSE)

---

## 🙏 Acknowledgements

- [Groq](https://groq.com) — blazing fast LLM inference
- [searchcraigslist.org](https://searchcraigslist.org) — nationwide Craigslist search
- [Google Fonts](https://fonts.google.com) — Syne, DM Mono, DM Sans
