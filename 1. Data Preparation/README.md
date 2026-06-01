# 1. Data Preparation

## Dataset Overview

The dataset `07_Ecommerce_Seller_Store.xlsx` contains **500 store records** across **5 e-commerce platforms** and **10 product categories**.

## Data Fields

| Field | Type | Description |
|-------|------|-------------|
| `Store_ID` | String | Unique store identifier (e.g., STR-12345) |
| `Store_Name` | String | Name of the store |
| `Platform` | String | E-commerce platform (13 raw variants → 5 actual) |
| `Seller_Level` | String | Seller tier (14 raw variants → 5 actual) |
| `Store_Tier` | String | Platform-specific tier (Mall, Official, Preferred, etc.) |
| `Category` | String | Primary product category |
| `Store_Status` | String | Active, Suspended, Warning, Inactive |
| `Registration_Date` | Date | Store registration date |
| `Total_GMV_VND` | Float | Gross Merchandise Value in VND |
| `Net_Revenue_VND` | Float | Revenue after platform fees and vouchers |
| `Net_Margin_Pct` | Float | Net margin % — **100% NULL in dataset** |
| `Total_Orders` | Integer | Total number of orders |
| `Avg_Rating` | Float | Store rating (1–5 scale) |
| `CTR_Pct` | Float | Click-through rate % |
| `Conv_Rate_Pct` | Float | Order conversion rate % |
| `ROAS` | Float | Return on Ad Spend |
| `Return_Rate_Pct` | Float | Product return rate % |
| `Cancel_Rate_Pct` | Float | Order cancellation rate % |
| `OnTime_Pct` | Float | On-time delivery rate % |
| `Penalty_Points` | Integer | Platform policy violation points |

## Dataset Size

- **Rows:** 500 store records
- **Platforms:** 5 (Shopee, Lazada, Tiki, Sendo, TikTok Shop)
- **Categories:** 10
- **Total GMV:** 364.7B VND
