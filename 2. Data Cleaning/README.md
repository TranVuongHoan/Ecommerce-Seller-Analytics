# 2. Data Cleaning

## Data Quality Issues Found

### Issue 1 — Net_Margin_% is 100% NULL (Critical)
- **Problem:** All 500 records have NULL for Net_Margin_%
- **Fix:** Recalculated as `Net_Revenue_VND / Total_GMV_VND`
- **Note:** This is revenue margin (after vouchers/fees), not true net margin (COGS not available)
- **Impact:** Cannot assess true profitability — COGS data must be added to source

### Issue 2 — Platform Name Variants (13 → 5)
- **Problem:** 13 different raw platform name strings for 5 actual platforms
- **Examples:** "Shopee", "shopee", "SHOPEE", "Shopee VN" all refer to Shopee
- **Fix:** Normalized to 5 standard platform names

### Issue 3 — Seller Level Variants (14 → 5)
- **Problem:** 14 raw variants for 5 seller levels
- **Examples:** "Star Seller", "Star", "Nguoi Ban Ngoi Sao" all mean Star tier
- **Fix:** Applied seller level normalization dictionary

### Issue 4 — Negative GMV Records
- **Problem:** 5 records with negative Total_GMV_VND
- **Likely cause:** Refund adjustments recorded as negative transactions
- **Fix:** Flagged for investigation; excluded from GMV totals

## Cleaning Summary

| Issue | Records Affected | Action |
|-------|-----------------|--------|
| Net_Margin_% NULL | 500 (100%) | Recalculated from revenue/GMV |
| Platform name variants | 500 (all) | Normalized to 5 platforms |
| Seller level variants | 500 (all) | Normalized to 5 levels |
| Negative GMV | 5 | Flagged, excluded from totals |
