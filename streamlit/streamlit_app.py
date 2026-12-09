"""
Books Sales Dashboard - Streamlit in Snowflake.

Self-contained: paste this whole file into a new Streamlit app in Snowsight.
It reads the mart tables that dbt builds. No credentials needed (runs inside Snowflake).
"""

import altair as alt
import streamlit as st
from snowflake.snowpark.context import get_active_session

# Change this if your dbt dev schema is different (target schema + "_MARTS").
MART_SCHEMA = "ANALYTICS.DBT_NMALE_MARTS"

st.set_page_config(page_title="Books Sales Dashboard", layout="wide")
session = get_active_session()


@st.cache_data
def load(table_name):
    df = session.table(f"{MART_SCHEMA}.{table_name}").to_pandas()
    df.columns = [c.upper() for c in df.columns]
    return df


def bar_chart(df, value_col, label_col, value_title, label_title):
    return (
        alt.Chart(df)
        .mark_bar()
        .encode(
            x=alt.X(f"{value_col}:Q", title=value_title),
            y=alt.Y(f"{label_col}:N", sort="-x", title=label_title),
            tooltip=[label_col, alt.Tooltip(f"{value_col}:Q", format=",.0f")],
        )
    )


# ---------------------------------------------------------------- header + KPIs
st.title("UK Bestselling Books, 2014-2023")
st.caption("Top 5,000 titles per year. Built with dbt on Snowflake.")

yearly = load("YEARLY_SALES_TRENDS").sort_values("SALES_YEAR")
latest = yearly.iloc[-1]

k1, k2, k3 = st.columns(3)
k1.metric("Total revenue (all years)", f"£{yearly['TOTAL_REVENUE'].sum() / 1e9:,.2f}B")
k2.metric("Copies sold (all years)", f"{yearly['TOTAL_BOOKS_SOLD'].sum() / 1e6:,.0f}M")
k3.metric(
    f"Revenue {int(latest['SALES_YEAR'])}",
    f"£{latest['TOTAL_REVENUE'] / 1e6:,.0f}M",
    f"{latest['REVENUE_GROWTH_PCT']:+.1f}% vs prior year",
)

# ---------------------------------------------------------------- yearly trend
st.subheader("Revenue by year")
st.altair_chart(
    alt.Chart(yearly)
    .mark_line(point=True)
    .encode(
        x=alt.X("SALES_YEAR:O", title="Year"),
        y=alt.Y("TOTAL_REVENUE:Q", title="Revenue (£)"),
        tooltip=["SALES_YEAR", alt.Tooltip("TOTAL_REVENUE:Q", format=",.0f"), "REVENUE_GROWTH_PCT"],
    ),
    use_container_width=True,
)

# ---------------------------------------------------------------- revenue leaders
left, right = st.columns(2)

with left:
    st.subheader("Top 10 authors by revenue")
    df = load("REVENUE_BY_AUTHOR").nlargest(10, "TOTAL_REVENUE")
    st.altair_chart(bar_chart(df, "TOTAL_REVENUE", "AUTHOR_NAME", "Revenue (£)", "Author"), use_container_width=True)

with right:
    st.subheader("Top 10 publishers by revenue")
    df = load("REVENUE_BY_PUBLISHER").nlargest(10, "TOTAL_REVENUE")
    st.altair_chart(bar_chart(df, "TOTAL_REVENUE", "PUBLISHER_NAME", "Revenue (£)", "Publisher group"), use_container_width=True)

st.subheader("Top 10 genres by revenue")
df = load("SALES_BY_GENRE").nlargest(10, "TOTAL_REVENUE")
st.altair_chart(bar_chart(df, "TOTAL_REVENUE", "GENRE", "Revenue (£)", "Genre"), use_container_width=True)

# ---------------------------------------------------------------- copies sold
left, right = st.columns(2)

with left:
    st.subheader("Top 10 authors by copies sold")
    df = load("TOP_SELLING_AUTHORS")
    st.altair_chart(bar_chart(df, "TOTAL_BOOKS_SOLD", "AUTHOR_NAME", "Copies sold", "Author"), use_container_width=True)

with right:
    st.subheader("Top 10 publishers by copies sold")
    df = load("TOP_SELLING_PUBLISHERS")
    st.altair_chart(bar_chart(df, "TOTAL_BOOKS_SOLD", "PUBLISHER_GROUP", "Copies sold", "Publisher group"), use_container_width=True)

# ---------------------------------------------------------------- top books per year
st.subheader("Top 10 books by revenue in a chosen year")
books = load("TOP_SELLING_BOOKS_BY_YEAR")
year = st.selectbox("Year", sorted(books["SALES_YEAR"].unique(), reverse=True))
df = books[books["SALES_YEAR"] == year].sort_values("RANK_IN_YEAR")
st.altair_chart(bar_chart(df, "TOTAL_REVENUE", "TITLE", "Revenue (£)", "Title"), use_container_width=True)
st.dataframe(
    df[["RANK_IN_YEAR", "TITLE", "AUTHOR_NAME", "TOTAL_BOOKS_SOLD", "TOTAL_REVENUE"]],
    hide_index=True,
    use_container_width=True,
)
