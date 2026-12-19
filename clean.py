import sqlite3
import pandas as pd

df = pd.read_csv("project1-retail/data/retail_sales.csv", low_memory=False)

industry_col = [c for c in df.columns if "NAICS" in c][0]
df = df.rename(columns={industry_col: "industry", "REF_DATE": "month", "GEO": "geo",
                        "VALUE": "sales_thousands", "Sales": "measure"})

df = df[df["Adjustments"] == "Unadjusted"]                       # one version of each number
df = df[["month", "geo", "industry", "measure", "sales_thousands"]]
df = df.dropna(subset=["sales_thousands"])                       # drop blank values

df["month"] = pd.to_datetime(df["month"])
df["year"] = df["month"].dt.year
df["month_num"] = df["month"].dt.month
df["month"] = df["month"].dt.strftime("%Y-%m-%d")

# Label each place so cities are never added to provinces
provinces = ["Newfoundland and Labrador", "Prince Edward Island", "Nova Scotia", "New Brunswick",
             "Quebec", "Ontario", "Manitoba", "Saskatchewan", "Alberta", "British Columbia",
             "Yukon", "Northwest Territories", "Nunavut"]
df["geo_level"] = df["geo"].apply(lambda g: "Canada" if g == "Canada" else ("Province" if g in provinces else "City"))

# Label each industry by the length of its code in square brackets
code = df["industry"].str.extract(r"\[(.*)\]")[0]
df["industry_level"] = code.apply(lambda c: "Total" if c == "44-45" else ("Category" if len(c) == 3 else "Detail"))

df.to_csv("project1-retail/retail_clean.csv", index=False)       # for Excel and Power BI

conn = sqlite3.connect("project1-retail/retail.db")              # for SQL
df.to_sql("sales", conn, if_exists="replace", index=False)
conn.close()

print(df.shape)
print(df.head())