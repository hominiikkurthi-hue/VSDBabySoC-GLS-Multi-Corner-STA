import csv
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def load(path):
    with open(path) as f:
        return {r["corner"]: r for r in csv.DictReader(f)}

ref = load("reports_ref/ref_sta_summary.csv")
mine = load("reports_mine/mine_sta_summary.csv")
corners = list(ref)

for col in ["worst_setup_slack", "worst_hold_slack", "wns", "tns"]:
    plt.figure(figsize=(12, 5))
    plt.plot(corners, [float(ref[c][col]) for c in corners], "o-", label="reference")
    plt.plot(corners, [float(mine[c][col]) for c in corners], "s--", label="mine")
    plt.axhline(0, color="black", linewidth=0.8)
    plt.title(col + " vs corner")
    plt.ylabel("ns")
    plt.xticks(rotation=60, ha="right")
    plt.grid(alpha=0.3)
    plt.legend()
    plt.tight_layout()
    plt.savefig("plots/" + col + ".png", dpi=150)
