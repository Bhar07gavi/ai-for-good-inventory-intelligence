import streamlit as st
import pandas as pd
from snowflake.snowpark.context import get_active_session

# --------------------------------------------------
# PAGE CONFIG
# --------------------------------------------------
st.set_page_config(
    page_title="AI for Good – Inventory Intelligence",
    page_icon="📦",
    layout="wide"
)

# --------------------------------------------------
# SIMPLE, CLEAN STYLING
# --------------------------------------------------
st.markdown("""
<style>
.stApp { background-color: #0E1117; }
h1, h2, h3 { color: #E5E7EB; }
[data-testid="stMetricValue"] { font-size: 32px; color: #22C55E; }
</style>
""", unsafe_allow_html=True)

# --------------------------------------------------
# SNOWFLAKE SESSION
# --------------------------------------------------
session = get_active_session()

# --------------------------------------------------
# TITLE
# --------------------------------------------------
st.title("📦 Inventory Intelligence for Essential Goods")
st.caption("Single-view monitoring to prevent stock-outs and reduce waste")

# --------------------------------------------------
# KPIs
# --------------------------------------------------
kpi = session.sql("""
SELECT *
FROM AI_FOR_GOOD.INVENTORY.INVENTORY_KPIS
""").to_pandas()

c1, c2, c3 = st.columns(3)
c1.metric("📍 Locations", int(kpi.TOTAL_LOCATIONS[0]))
c2.metric("📦 Items Tracked", int(kpi.TOTAL_ITEMS[0]))
c3.metric("🚨 Critical Items", int(kpi.CRITICAL_ITEMS[0]))

st.divider()

# --------------------------------------------------
# INVENTORY HEALTH HEATMAP (LATEST SNAPSHOT)
# --------------------------------------------------
st.subheader("📊 Inventory Health Heatmap (Latest Status)")

health = session.sql("""
SELECT
    location,
    item,
    stock_status,
    stock_date
FROM AI_FOR_GOOD.INVENTORY.STOCK_HEALTH
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY location, item
    ORDER BY stock_date DESC
) = 1
""").to_pandas()

pivot = health.pivot_table(
    index="LOCATION",
    columns="ITEM",
    values="STOCK_STATUS",
    aggfunc="first"
).fillna("—")

def color_status(val):
    if val == "CRITICAL":
        return "background-color:#DC2626; color:white; font-weight:700;"
    if val == "LOW":
        return "background-color:#F97316; color:black; font-weight:700;"
    if val == "OK":
        return "background-color:#FACC15; color:black; font-weight:700;"
    if val == "OVERSTOCK":
        return "background-color:#22C55E; color:black; font-weight:700;"
    return "color:#9CA3AF;"

st.dataframe(
    pivot.style.applymap(color_status),
    use_container_width=True
)

st.caption("🔴 Critical | 🟠 Low | 🟡 OK | 🟢 Overstock")

st.divider()

# --------------------------------------------------
# ACTION PRIORITY LIST (WHAT TO DO NOW)
# --------------------------------------------------
st.subheader("⚡ Immediate Action Required")

actions = session.sql("""
SELECT
    location,
    item,
    stock_status,
    risk_band,
    reorder_qty
FROM AI_FOR_GOOD.INVENTORY.REORDER_RECOMMENDATIONS
ORDER BY
    CASE
        WHEN risk_band = 'VERY_HIGH' THEN 1
        WHEN risk_band = 'HIGH' THEN 2
        ELSE 3
    END,
    reorder_qty DESC
LIMIT 10
""").to_pandas()

if not actions.empty:
    st.dataframe(actions, use_container_width=True)
else:
    st.success("✅ No urgent actions at the moment.")

st.divider()

# --------------------------------------------------
# STOCK-OUT COUNTDOWN (PREDICTIVE FEEL)
# --------------------------------------------------
st.subheader("⏳ Stock-Out Countdown (Days Remaining)")

countdown = session.sql("""
SELECT
    location,
    item,
    ROUND(days_of_stock, 1) AS days_left,
    stock_status
FROM AI_FOR_GOOD.INVENTORY.STOCK_HEALTH
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY location, item
    ORDER BY stock_date DESC
) = 1
AND stock_status IN ('CRITICAL','LOW')
ORDER BY days_left
""").to_pandas()

st.dataframe(countdown, use_container_width=True)

st.divider()

# --------------------------------------------------
# ALERTS
# --------------------------------------------------
st.subheader("🚨 Active Stock Alerts")

alerts = session.sql("""
SELECT
    alert_date,
    location,
    item,
    priority,
    message
FROM AI_FOR_GOOD.INVENTORY.STOCK_ALERTS
ORDER BY alert_date DESC
""").to_pandas()

if not alerts.empty:
    alerts["PRIORITY"] = alerts["PRIORITY"].replace({
        "VERY_HIGH": "🔴 VERY HIGH",
        "HIGH": "🟠 HIGH"
    })
    st.dataframe(alerts, use_container_width=True)
else:
    st.success("No active alerts.")

st.divider()

# --------------------------------------------------
# REORDER PLAN + EXPORT
# --------------------------------------------------
st.subheader("📦 Reorder Recommendations")

reorder = session.sql("""
SELECT *
FROM AI_FOR_GOOD.INVENTORY.REORDER_RECOMMENDATIONS
ORDER BY reorder_qty DESC
""").to_pandas()

st.dataframe(reorder, use_container_width=True)

csv = reorder.to_csv(index=False).encode("utf-8")
st.download_button(
    "⬇️ Download Reorder Plan (CSV)",
    csv,
    "reorder_plan.csv",
    "text/csv"
)

# --------------------------------------------------
# EXPLAINABILITY (SHORT & CLEAN)
# --------------------------------------------------
with st.expander("🧠 How risk is calculated"):
    st.markdown("""
- **Days of Stock** = Closing Stock ÷ Daily Consumption  
- **CRITICAL** → Stock below supplier lead time  
- **LOW** → Stock approaching lead time  
- **OVERSTOCK** → Excess beyond safe buffer  

Designed to trigger **early, actionable alerts**.
""")

st.markdown("---")
st.caption("AI for Good • Snowflake • Hack2Skills")
