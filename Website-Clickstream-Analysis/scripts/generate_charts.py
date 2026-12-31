"""Generate charts from the included synthetic clickstream CSV."""
import csv
from collections import Counter
from pathlib import Path
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
CSV_PATH = ROOT / "data" / "clickstream.csv"
OUT = ROOT / "output" / "charts"
OUT.mkdir(parents=True, exist_ok=True)

with CSV_PATH.open(newline="", encoding="utf-8") as f:
    records = list(csv.DictReader(f))

def save_bar(counter, title, xlabel, filename, rotate=0):
    items = counter.most_common()
    labels = [str(k) for k, _ in items]
    values = [v for _, v in items]
    plt.figure(figsize=(10, 5))
    plt.bar(labels, values)
    plt.title(title)
    plt.xlabel(xlabel)
    plt.ylabel("Requests")
    plt.xticks(rotation=rotate, ha="right" if rotate else "center")
    plt.tight_layout()
    plt.savefig(OUT / filename, dpi=150)
    plt.close()

save_bar(Counter(r["page"] for r in records), "Most Visited Pages", "Page", "most_visited_pages.png", 35)
save_bar(Counter(r["status_code"] for r in records), "Requests by HTTP Status Code", "HTTP status code", "http_status_codes.png")
save_bar(Counter(r["browser"] for r in records), "Browser Share", "Browser", "browser_share.png")
save_bar(Counter(r["referrer"] for r in records), "Traffic Sources", "Referrer", "traffic_sources.png")

hour_counts = Counter(int(r["timestamp"][11:13]) for r in records)
hours = list(range(24))
plt.figure(figsize=(10, 5))
plt.plot(hours, [hour_counts[h] for h in hours], marker="o")
plt.title("Hourly Website Traffic")
plt.xlabel("Hour of Day")
plt.ylabel("Visits")
plt.xticks(hours)
plt.grid(True, alpha=0.3)
plt.tight_layout()
plt.savefig(OUT / "hourly_traffic.png", dpi=150)
plt.close()

print(f"Charts saved to: {OUT}")
