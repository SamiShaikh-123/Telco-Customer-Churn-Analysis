import pandas as pd
df=pd.read_csv("Telco_customer_churn.csv")
# #load and inspect raw dataset
# print("Shape:",df.shape)
# print(df.head())
# print(df.info())
# print(df.columns.tolist())

# #Missing and blank values
# print(df.isna().sum())
# blank_counts = df.astype("string").apply(
#     lambda col: col.str.strip().eq("").sum()
# )
# print(blank_counts)

# # Inspect missing TotalCharges records
# missing_total = df[
#     df["TotalCharges"].astype("string").str.strip().eq("")
# ]
# print(missing_total[
#     ["customerID", "tenure", "MonthlyCharges", "TotalCharges"]
# ])

#cleaning 
df["TotalCharges"] = pd.to_numeric(
    df["TotalCharges"].str.strip(), errors="coerce"
)
df["TotalCharges"] = df["TotalCharges"].fillna(0)
print(df["TotalCharges"].isna().sum())

# # Duplicates and customer IDs
# print("Exact duplicate rows:", df.duplicated().sum())
# print("Duplicate customer IDs:", df["customerID"].duplicated().sum())
# dupes = df[df["customerID"].duplicated(keep=False)]
# print(dupes.sort_values("customerID").head(20))

# #Convert TotalCharges safely
# df["TotalCharges"] = df["TotalCharges"].astype("string").str.strip()
# df["TotalCharges"] = df["TotalCharges"].replace("", pd.NA)
# df["TotalCharges"] = pd.to_numeric(df["TotalCharges"], errors="coerce")
# print("Missing TotalCharges:", df["TotalCharges"].isna().sum())
# print(df.loc[df["TotalCharges"].isna(),
#              ["customerID", "tenure", "MonthlyCharges", "TotalCharges"]])

# #Validate categories, ranges, and types
# print(df.dtypes)
# for col in ["Churn", "Contract", "InternetService", "TechSupport"]:
#     print("\\n", col)
#     print(df[col].value_counts(dropna=False))
# print(df[["tenure", "MonthlyCharges", "TotalCharges"]].describe())
# print("Duplicate IDs remaining:", df["customerID"].duplicated().sum())
# print(df.isna().sum())

# # tenure grouping
# df["tenure_group"] = pd.cut(
#     df["tenure"],
#     bins=[-1, 12, 24, 48, 72],
#     labels=["0-12 months", "13-24 months",
#             "25-48 months", "49-72 months"]
# )
# print(df["tenure_group"])

# # Churn metrics
# total = len(df)
# churned = (df["Churn"] == "Yes").sum()
# rate = churned / total * 100
# print("Total customers:", total)
# print("Churned customers:", churned)
# print(f"Churn rate: {rate:.2f}%")
# print(df.groupby("Contract")["Churn"]
#         .apply(lambda x: (x == "Yes").mean() * 100)
#         .sort_values(ascending=False))


#Export a separate cleaned file
df.to_csv("Telco_Churn_Cleaned.csv", index=False)
print("Saved: Telco_Churn_Cleaned.csv")