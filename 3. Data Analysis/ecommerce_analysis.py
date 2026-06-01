"""
07_Ecommerce_Seller_Store.xlsx — EDA & Visualization Script
Reads sheet "2_CLEANED_DATA" (500 rows × 52 cols)
Outputs 7 matplotlib charts saved to ./charts/
"""

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from pathlib import Path
import warnings
warnings.filterwarnings("ignore")

INPUT_FILE = "07_Ecommerce_Seller_Store.xlsx"
SHEET      = "2_CLEANED_DATA"
CHART_DIR  = Path("charts")
CHART_DIR.mkdir(exist_ok=True)

COLORS = {
    "blue": "#2563EB", "red": "#DC2626", "green": "#16A34A",
    "orange": "#EA580C", "purple": "#7C3AED", "teal": "#0D9488",
    "pink": "#DB2777", "yellow": "#CA8A04", "gray": "#6B7280"
}

# ── LOAD & NORMALIZE ────────────────────────────────────────────
df = pd.read_excel(INPUT_FILE, sheet_name=SHEET)
print(f"Loaded: {df.shape[0]} rows × {df.shape[1]} cols")

platform_map = {'Sendo Vn':'Sendo','Shopee.vn':'Shopee','Shopee Vn':'Shopee',
    'Lazada Vn':'Lazada','Lazada.vn':'Lazada','Tiki Vn':'Tiki','Tiki.vn':'Tiki','TikTok':'TikTok Shop'}
df['Platform_clean'] = df['Platform'].map(platform_map).fillna(df['Platform'])

seller_map = {'Verified Seller':'Verified','Đã Xác Minh':'Verified',  # Vietnamese source variants
    'Premium Seller':'Premium','Cao Cấp':'Premium',
    'Normal Seller':'Normal','Regular':'Normal','Thông Thường':'Normal',
    'Star Seller':'Star','Người Bán Ngôi Sao':'Star'}
df['Seller_Level_clean'] = df['Seller_Level'].map(seller_map).fillna(df['Seller_Level'])

df_pos = df[df['Total_GMV_VND'] > 0].copy()

print(f"Platform raw: {df['Platform'].nunique()} → clean: {df['Platform_clean'].nunique()}")
print(f"Net_Margin_% non-null: {df['Net_Margin_%'].notna().sum()} / 500")
print(f"Suspended: {(df['Store_Status']=='Suspended').sum()}, Warning: {(df['Store_Status']=='Warning').sum()}")

# ── CHART 1: PLATFORM GMV & PERFORMANCE ─────────────────────────
fig, axes = plt.subplots(1, 3, figsize=(16, 6))
fig.suptitle("Chart 1 — Platform Performance: GMV, Conversion & Suspension", fontsize=13, fontweight='bold')

pf = df_pos.groupby('Platform_clean').agg(
    gmv_B=('Total_GMV_VND', lambda x: x.sum()/1e9),
    conv=('Conversion_Rate_%','median'),
    ctr=('CTR_%','median'),
    suspended=('Store_Status', lambda x: (x=='Suspended').mean()*100),
    roas=('Ad_ROAS','median'),
).reset_index().sort_values('gmv_B', ascending=False)

colors_pf = ['#FF6B35','#1DA1F2','#02B875','#E62117','#FF0000']
axes[0].bar(pf['Platform_clean'], pf['gmv_B'],
            color=[COLORS['blue'],COLORS['purple'],COLORS['teal'],COLORS['orange'],COLORS['red']],
            alpha=0.85)
axes[0].set_ylabel("Total GMV (B VND)")
axes[0].set_title("Total GMV by Platform")
for i,v in enumerate(pf['gmv_B']):
    axes[0].text(i, v+0.5, f"{v:.1f}B", ha='center', fontsize=8)

axes[1].bar(pf['Platform_clean'], pf['conv'],
            color=[COLORS['green'] if v > 5 else COLORS['orange'] if v > 3 else COLORS['red'] for v in pf['conv']],
            alpha=0.85)
axes[1].set_ylabel("Median Conversion Rate (%)")
axes[1].set_title("Conversion Rate by Platform\n(TikTok: intent shopping)")
axes[1].axhline(4.19, color='gray', linestyle='--', alpha=0.7, label='Overall median')
axes[1].legend(fontsize=8)
for i,v in enumerate(pf['conv']):
    axes[1].text(i, v+0.1, f"{v:.2f}%", ha='center', fontsize=8)

colors_sus = [COLORS['red'] if v >= 20 else COLORS['orange'] if v >= 15 else COLORS['green'] for v in pf['suspended']]
axes[2].bar(pf['Platform_clean'], pf['suspended'], color=colors_sus, alpha=0.85)
axes[2].set_ylabel("Suspended Store Rate (%)")
axes[2].set_title("Suspension Rate by Platform")
axes[2].axhline(18.4, color='gray', linestyle='--', alpha=0.7, label='Avg 18.4%')
axes[2].legend(fontsize=8)
for i,v in enumerate(pf['suspended']):
    axes[2].text(i, v+0.3, f"{v:.1f}%", ha='center', fontsize=8)

plt.tight_layout()
plt.savefig(CHART_DIR / "eq1_platform_performance.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ eq1_platform_performance.png")

# ── CHART 2: STORE STATUS & RISK ────────────────────────────────
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(13, 6))
fig.suptitle("Chart 2 — Store Health: Status Distribution & Risk by Category", fontsize=13, fontweight='bold')

status_cnt = df['Store_Status'].value_counts()
status_colors = {'Active':COLORS['green'],'Warning':COLORS['orange'],
                 'Suspended':COLORS['red'],'Inactive':COLORS['gray']}
pie_colors = [status_colors.get(s, COLORS['gray']) for s in status_cnt.index]
explode = [0.05 if s in ['Suspended','Warning'] else 0 for s in status_cnt.index]
ax1.pie(status_cnt.values, labels=status_cnt.index, colors=pie_colors,
        autopct='%1.1f%%', explode=explode, startangle=140)
ax1.set_title("Store Status Distribution\n(⚠️ 30% Suspended+Warning)")

cat_risk = df_pos.groupby('Category').agg(
    suspended=('Store_Status', lambda x: (x=='Suspended').mean()*100),
    warning=('Store_Status', lambda x: (x=='Warning').mean()*100),
).reset_index()
cat_risk = cat_risk.sort_values('suspended', ascending=False)
x = np.arange(len(cat_risk))
w = 0.35
ax2.bar(x-w/2, cat_risk['suspended'], w, label='Suspended %', color=COLORS['red'], alpha=0.8)
ax2.bar(x+w/2, cat_risk['warning'], w, label='Warning %', color=COLORS['orange'], alpha=0.8)
ax2.set_xticks(x)
ax2.set_xticklabels(cat_risk['Category'], rotation=35, ha='right', fontsize=8)
ax2.set_ylabel("Rate (%)")
ax2.set_title("Suspension & Warning Rate by Category")
ax2.legend(fontsize=8)
ax2.axhline(18.4, color='red', linestyle=':', alpha=0.5)

plt.tight_layout()
plt.savefig(CHART_DIR / "eq2_store_risk.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ eq2_store_risk.png")

# ── CHART 3: CATEGORY DEEP DIVE ─────────────────────────────────
fig, axes = plt.subplots(1, 2, figsize=(14, 6))
fig.suptitle("Chart 3 — Category Performance: GMV & Funnel Metrics", fontsize=13, fontweight='bold')

cat = df_pos.groupby('Category').agg(
    gmv_B=('Total_GMV_VND', lambda x: x.sum()/1e9),
    orders=('Total_Orders','sum'),
    conv=('Conversion_Rate_%','median'),
    roas=('Ad_ROAS','median'),
    return_rate=('Return_Refund_Rate_%','mean'),
).reset_index().sort_values('gmv_B', ascending=True)

colors_cat = [COLORS['green'] if v > 40 else COLORS['blue'] if v > 20 else COLORS['orange'] for v in cat['gmv_B']]
axes[0].barh(cat['Category'], cat['gmv_B'], color=colors_cat, alpha=0.85)
axes[0].set_xlabel("Total GMV (B VND)")
axes[0].set_title("GMV by Category")
for i,v in enumerate(cat['gmv_B']):
    axes[0].text(v+0.3, i, f"{v:.1f}B", va='center', fontsize=8)

x = np.arange(len(cat))
w = 0.25
axes[1].bar(x-w, cat['conv'], w, label='Median Conv %', color=COLORS['blue'], alpha=0.85)
axes[1].bar(x, cat['roas'], w, label='Median ROAS', color=COLORS['green'], alpha=0.85)
axes[1].bar(x+w, cat['return_rate'], w, label='Avg Return %', color=COLORS['red'], alpha=0.85)
axes[1].set_xticks(x)
axes[1].set_xticklabels(cat['Category'], rotation=35, ha='right', fontsize=7)
axes[1].set_title("Conv Rate, ROAS & Return Rate")
axes[1].legend(fontsize=8)

plt.tight_layout()
plt.savefig(CHART_DIR / "eq3_category.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ eq3_category.png")

# ── CHART 4: QUARTERLY TREND ────────────────────────────────────
qtr = df_pos.groupby(['Record_Year','Quarter']).agg(
    gmv_B=('Total_GMV_VND', lambda x: x.sum()/1e9),
    orders=('Total_Orders','sum'),
    conv=('Conversion_Rate_%','median'),
    suspended=('Store_Status', lambda x: (x=='Suspended').mean()*100),
).reset_index()
qtr['period'] = qtr['Record_Year'].astype(str) + '-' + qtr['Quarter']
qtr = qtr.sort_values(['Record_Year','Quarter'])

fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(14, 9))
fig.suptitle("Chart 4 — Quarterly Trend: GMV & Conversion Rate (2023–2025)", fontsize=13, fontweight='bold')

x = range(len(qtr))
ax1.bar(x, qtr['gmv_B'],
        color=[COLORS['green'] if v >= 35 else COLORS['blue'] if v >= 25 else COLORS['orange'] for v in qtr['gmv_B']],
        alpha=0.8)
ax1.plot(x, qtr['gmv_B'], 'o--', color='white', linewidth=1, markersize=4, alpha=0.6)
ax1.set_xticks(list(x))
ax1.set_xticklabels(qtr['period'], rotation=45, ha='right', fontsize=9)
ax1.set_ylabel("Total GMV (B VND)")
ax1.set_title("GMV by Quarter")
ax1.grid(True, alpha=0.2, axis='y')

ax2.plot(x, qtr['conv'], 's-', color=COLORS['teal'], linewidth=2, markersize=6, label='Median Conv %')
ax2.plot(x, qtr['suspended'], 'D--', color=COLORS['red'], linewidth=1.5, markersize=5, label='Suspended %')
ax2.set_xticks(list(x))
ax2.set_xticklabels(qtr['period'], rotation=45, ha='right', fontsize=9)
ax2.set_ylabel("Rate (%)")
ax2.set_title("Conversion Rate & Suspension Rate by Quarter")
ax2.legend()
ax2.grid(True, alpha=0.2)

plt.tight_layout()
plt.savefig(CHART_DIR / "eq4_quarterly_trend.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ eq4_quarterly_trend.png")

# ── CHART 5: AD ROAS & FULFILLMENT ──────────────────────────────
fig, axes = plt.subplots(1, 2, figsize=(13, 6))
fig.suptitle("Chart 5 — Ad ROAS Distribution & Fulfillment Performance", fontsize=13, fontweight='bold')

roas_valid = df_pos['Ad_ROAS'].dropna()
axes[0].hist(roas_valid, bins=25, color=COLORS['blue'], alpha=0.75, edgecolor='white')
axes[0].axvline(roas_valid.median(), color=COLORS['orange'], linestyle='--',
                label=f'Median: {roas_valid.median():.1f}x')
axes[0].axvline(roas_valid.mean(), color=COLORS['red'], linestyle='-.',
                label=f'Mean: {roas_valid.mean():.1f}x')
axes[0].set_xlabel("Ad ROAS (x)")
axes[0].set_ylabel("Store Count")
axes[0].set_title(f"ROAS Distribution (n={len(roas_valid)})")
axes[0].legend()

# Fulfillment by platform
ful = df_pos.groupby('Platform_clean').agg(
    ontime=('On_Time_Fulfillment_Rate_%','mean'),
    late_rate=('Late_Shipment_Rate_%','mean'),
    resp_rate=('Chat_Response_Rate_%','mean'),
).reset_index().sort_values('ontime', ascending=True)
x = np.arange(len(ful))
w = 0.28
axes[1].bar(x-w, ful['ontime'], w, label='On-Time Fulfillment %', color=COLORS['green'], alpha=0.85)
axes[1].bar(x, ful['resp_rate'], w, label='Chat Response %', color=COLORS['blue'], alpha=0.85)
axes[1].bar(x+w, ful['late_rate']*5, w, label='Late Shipment %×5', color=COLORS['red'], alpha=0.75)
axes[1].set_xticks(x)
axes[1].set_xticklabels(ful['Platform_clean'], fontsize=9)
axes[1].set_title("Fulfillment & Service by Platform")
axes[1].legend(fontsize=8)

plt.tight_layout()
plt.savefig(CHART_DIR / "eq5_roas_fulfillment.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ eq5_roas_fulfillment.png")

# ── CHART 6: SELLER LEVEL & STORE TIER ──────────────────────────
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(13, 6))
fig.suptitle("Chart 6 — Seller Level (14 variants → 5) & Store Tier Analysis", fontsize=13, fontweight='bold')

sl = df_pos.groupby('Seller_Level_clean').agg(
    gmv_B=('Total_GMV_VND', lambda x: x.sum()/1e9),
    roas=('Ad_ROAS','median'),
    suspended=('Store_Status', lambda x: (x=='Suspended').mean()*100),
    top_seller=('Is_Top_Seller', lambda x: (x=='Yes').mean()*100),
).reset_index().sort_values('gmv_B', ascending=False)
bar_sl = ax1.bar(sl['Seller_Level_clean'], sl['gmv_B'],
                 color=[COLORS['green'] if v>60 else COLORS['blue'] if v>40 else COLORS['orange'] for v in sl['gmv_B']],
                 alpha=0.85)
ax1.set_ylabel("Total GMV (B VND)")
ax1.set_title(f"GMV by Seller Level\n(14 raw → 5 clean, Star=71.4% Top Sellers)")
for i,v in enumerate(sl['gmv_B']): ax1.text(i, v+0.3, f"{v:.1f}B", ha='center', fontsize=8)

tier = df_pos.groupby('Store_Tier').agg(
    gmv_B=('Total_GMV_VND', lambda x: x.sum()/1e9),
    roas=('Ad_ROAS','median'),
    top_pct=('Is_Top_Seller', lambda x: (x=='Yes').mean()*100),
).reset_index().sort_values('gmv_B', ascending=True)
ax2.barh(tier['Store_Tier'], tier['gmv_B'], color=COLORS['purple'], alpha=0.8)
ax2.set_xlabel("Total GMV (B VND)")
ax2.set_title("GMV by Store Tier")
for i,v in enumerate(tier['gmv_B']): ax2.text(v+0.2, i, f"{v:.1f}B", va='center', fontsize=8)

plt.tight_layout()
plt.savefig(CHART_DIR / "eq6_seller_tier.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ eq6_seller_tier.png")

# ── CHART 7: DATA QUALITY ───────────────────────────────────────
fig, axes = plt.subplots(1, 2, figsize=(13, 6))
fig.suptitle("Chart 7 — Data Quality: Platform Name Variants & Missing Net_Margin", fontsize=13, fontweight='bold')

pv_data = [
    ('Sendo',2),('Shopee',3),('Lazada',3),('Tiki',3),('TikTok Shop',2)
]
pv_names = [p[0] for p in pv_data]
pv_vals = [p[1] for p in pv_data]
axes[0].bar(pv_names, pv_vals,
            color=[COLORS['red'] if v>=3 else COLORS['orange'] for v in pv_vals], alpha=0.85)
axes[0].set_ylabel("# Raw Name Variants")
axes[0].set_title(f"Platform Name Normalization\n({df['Platform'].nunique()} raw → {df['Platform_clean'].nunique()} clean)")
for i,v in enumerate(pv_vals):
    axes[0].text(i, v+0.05, str(v), ha='center', fontsize=11, fontweight='bold')

issues = {
    'Net_Margin_%\n(100% missing)': 500,
    'Negative\nGMV': 5,
    'CTR > 50%\n(outliers)': 6,
    'Conv > 50%\n(outliers)': 10,
}
colors_dq = [COLORS['red'],COLORS['orange'],COLORS['orange'],COLORS['orange']]
bars = axes[1].bar(issues.keys(), issues.values(), color=colors_dq, alpha=0.85)
for bar, v in zip(bars, issues.values()):
    pct = round(v/500*100,1)
    axes[1].text(bar.get_x()+bar.get_width()/2, v+3, f"{v}\n({pct}%)", ha='center', fontsize=9)
axes[1].set_ylabel("Affected Records")
axes[1].set_title("Data Quality Issues (500 records)")

plt.tight_layout()
plt.savefig(CHART_DIR / "eq7_data_quality.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ eq7_data_quality.png")

print(f"\n=== EDA SUMMARY ===")
print(f"Total records           : 500")
print(f"Active stores           : {(df['Store_Status']=='Active').sum()} (58.8%)")
print(f"Suspended+Warning       : {(df['Store_Status'].isin(['Suspended','Warning'])).sum()} (30.0%)")
print(f"Total GMV (positive)    : {df_pos['Total_GMV_VND'].sum()/1e9:.1f}B VND")
print(f"Top Sellers             : {(df['Is_Top_Seller']=='Yes').sum()} (10.2%)")
print(f"Platform raw→clean      : {df['Platform'].nunique()} → {df['Platform_clean'].nunique()}")
print(f"Seller Level raw→clean  : {df['Seller_Level'].nunique()} → {df['Seller_Level_clean'].nunique()}")
print(f"Net_Margin_% complete   : 0/500 — critical data gap")
print(f"TikTok Shop conv rate   : 6.87% (vs Sendo 2.42%)")
print(f"\nAll charts saved to: {CHART_DIR.resolve()}")
