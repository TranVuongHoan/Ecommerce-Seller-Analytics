# 🛒 E-commerce Seller & Store Analytics

This repository contains a comprehensive analysis of e-commerce seller and store performance data extracted from `07_Ecommerce_Seller_Store.xlsx`. The analysis covers 500 stores across 5 major Vietnamese e-commerce platforms: Shopee, Lazada, Tiki, Sendo, and TikTok Shop.

---

## 📁 Repository Structure

| Folder | Contents |
|--------|----------|
| `1. Data Preparation/` | Dataset overview, field descriptions |
| `2. Data Cleaning/` | Platform & seller level normalization |
| `3. Data Analysis/` | 20 SQL queries + 7 Python EDA charts |
| `4. Report Creation/` | Interactive HTML dashboard |

---

## 🔑 Key Findings

- **30% of stores at risk** — 92 Suspended + 58 Warning out of 500
- **Net_Margin_% is 100% NULL** — most critical profitability KPI missing
- **TikTok Shop conversion: 6.87%** vs Sendo: 2.42% — 2.8× higher
- **Electronics: 37% of GMV** but highest suspended rate (23.2%)
- **13 raw platform names** for 5 actual platforms; 14 Seller Level variants for 5 levels

---

## 🛠️ Tools Used
- **Python** — pandas, matplotlib
- **SQL** — DuckDB/PostgreSQL compatible
- **HTML/JS/Chart.js** — Interactive dashboard
