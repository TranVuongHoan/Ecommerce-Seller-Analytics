# 3. Data Analysis

## Analysis Overview

20 SQL queries and 7 Python EDA charts covering platform comparison, category performance, seller tier analysis, and store risk profiling.

---

## 1. Portfolio Overview

- **Total Stores:** 500
- **Total GMV:** 364.7B VND
- **Total Orders:** 5.03 Million
- **Avg Rating:** 4.28 / 5
- **Active Stores:** 294 (58.8%)
- **Suspended:** 92 (18.4%)
- **Warning:** 58 (11.6%)
- **Inactive:** 56 (11.2%)

---

## 2. Platform Comparison

| Platform | Stores | GMV (B VND) | Orders | Avg Conv% | Avg ROAS | Suspended% |
|----------|--------|-------------|--------|-----------|----------|------------|
| Shopee | 98 | 79.5 | 1.15M | 4.89% | 12.31× | 18.4% |
| TikTok Shop | 91 | 72.6 | 1.36M | **6.78%** | 11.69× | 18.7% |
| Tiki | 98 | 72.1 | 1.12M | 5.74% | 12.16× | **21.4%** |
| Sendo | 107 | 72.0 | 0.56M | **2.42%** | 11.06× | 18.7% |
| Lazada | 101 | 68.6 | 0.78M | 3.90% | **10.58×** | 15.8% |

---

## 3. Category Performance

| Category | GMV (B VND) | Avg Conv% | Return% | Suspended% |
|----------|-------------|-----------|---------|------------|
| Electronics | 135.9 | 3.93% | 3.35% | **23.2%** |
| Home & Living | 53.1 | 4.68% | 3.46% | 17.6% |
| Fashion & Apparel | 52.8 | 4.04% | 3.28% | **24.5%** |
| Health & Wellness | 20.7 | **5.86%** | **2.80%** | 21.7% |
| Books & Stationery | 3.8 | 3.90% | 2.66% | **8.8%** |

---

## 4. Seller Level Analysis

| Level | Stores | GMV (B VND) | Avg Conv% | Suspended% |
|-------|--------|-------------|-----------|------------|
| Star | 70 | 53.4 | **4.75%** | 21.4% |
| Trusted | 35 | 29.3 | 4.76% | 11.4% |
| Verified | 157 | 121.5 | 3.93% | 18.5% |
| Normal | 117 | 85.6 | 4.34% | 17.1% |
| Premium | 116 | 75.0 | 3.98% | 20.7% |

---

## Further Exploration

- **Penalty Points Analysis:** Which violation types most predict suspension?
- **Rating vs Revenue:** Does higher rating lead to higher GMV?
- **Category Seasonality:** Q4 GMV spike patterns by category
- **Store Longevity:** Do older stores have lower suspension rates?
- **True Profitability:** Add COGS data to calculate actual net margin
