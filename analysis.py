import pandas as pd
import matplotlib.pyplot as plt

customers = pd.read_csv("../data/customers.csv", parse_dates=["signup_date"])
tx = pd.read_csv("../data/transactions.csv", parse_dates=["txn_date"])
tx = tx[tx["status"]=="completed"].copy()

firsts = tx.groupby("customer_id", as_index=False)["txn_date"].min().rename(columns={"txn_date":"first_date"})
merged = tx.merge(firsts, on="customer_id", how="left")
mask = (merged["txn_date"] > merged["first_date"]) & (merged["txn_date"] <= merged["first_date"] + pd.Timedelta(days=30))
repeaters = merged[mask].groupby("customer_id")["txn_date"].min().reset_index().rename(columns={"txn_date":"second_date"})

cohort = firsts.assign(cohort_day=firsts["first_date"].dt.date).groupby("cohort_day").size().reset_index(name="customers")
rmap = firsts.merge(repeaters, on="customer_id", how="inner")
counts = rmap["first_date"].dt.date.value_counts()
cohort["repeaters"] = cohort["cohort_day"].map(counts).fillna(0).astype(int)
cohort["repeat30_pct"] = (cohort["repeaters"]/cohort["customers"]*100).round(2)

plt.figure()
plt.plot(cohort["cohort_day"], cohort["repeat30_pct"])
plt.title("Repeat Within 30 Days — Daily Cohort (%)")
plt.xlabel("Cohort Day"); plt.ylabel("Repeat-30 %")
plt.tight_layout(); plt.savefig("outputs/cohort_repeat30.png")

seconds = merged[mask].groupby("customer_id")["txn_date"].min().reset_index()
seconds = seconds.merge(firsts, on="customer_id", how="left")
days = (seconds["txn_date"] - seconds["first_date"]).dt.days
plt.figure()
plt.hist(days, bins=30)
plt.title("Days to Repeat (Customers with Repeat)")
plt.xlabel("Days"); plt.ylabel("Customers")
plt.tight_layout(); plt.savefig("outputs/days_to_repeat_hist.png")

print("Saved charts to python/outputs/.")
