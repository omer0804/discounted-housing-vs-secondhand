"""Recreate the SQL views used by the Power BI model from the published CSVs."""
import csv, json, sys, statistics as st
from collections import defaultdict
from pathlib import Path

root = Path(sys.argv[1])
out = Path(__file__).parent
def read(path): 
    with (root / path).open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))
raw = "data/raw/"
index = {(int(r["year"]), int(r["month"])): float(r["index_value"]) for r in read(raw+"construction_input_index_2026-12-14.csv")}
years = defaultdict(list)
for (y,m),v in index.items(): years[y].append(v)
annual_ix = {y:st.mean(v) for y,v in years.items()}
rates = defaultdict(list)
for r in read(raw+"mortgage_rates_2026-12-14.csv"):
    if r["track"]=="unindexed_all" and r["rate_pct"]: rates[int(r["year"])].append(float(r["rate_pct"]))
annual_rate = {y:st.mean(v) for y,v in rates.items()}
deals = defaultdict(list)
for r in read("data/clean/secondhand_deals_clean.csv"):
    deals[r["city_name"],int(r["Year"])].append(float(r["price_per_sqm"]))
market = defaultdict(dict)
for (c,y),v in sorted(deals.items()): market[c][y]=[st.median(v),len(v)]
groups=defaultdict(list)
for r in read("data/clean/discounted_projects_clean.csv"):
    if r["program"]!="mechir_lamishtaken" or not r["price_per_sqm_site"] or not r["lottery_year"]: continue
    c,y=r["city"],int(r["lottery_year"])
    if y>2024 or not all(len(deals.get((c,t),[]))>=30 for t in range(y,2025)): continue
    try:
        date=lambda s: (int(s[:4]),int(s[5:7]))
        price=float(r["price_per_sqm_site"])*1.17*index[date(r["lottery_date"])]/index[date(r["price_base_date"])]
    except (KeyError,ValueError): continue
    groups[c,y].append((price,float(r["grant_nis"] or 0)))
tax=defaultdict(list)
for r in read(raw+"purchase_tax_brackets_2026-12-14.csv"):
    for y in range(2016,2025):
        if r["valid_from"]<=f"{y}-07-01"<=r["valid_to"]:
            tax[y].append([float(r["bracket_from_nis"]),float(r["bracket_to_nis"]) if r["bracket_to_nis"] else None,float(r["rate_pct"])])
coords={r["city_name"]:[float(r["lat"]),float(r["lon"])] for r in read(raw+"city_coordinates_2026-12-15.csv") if r["lat"] and r["lon"]}
data={"groups":[[c,y,st.mean(x[0] for x in g),st.mean(x[1] for x in g),len(g)] for (c,y),g in sorted(groups.items())],"market":market,"rates":annual_rate,"index":annual_ix,"tax":tax,"coords":{c:v for c,v in coords.items() if c in market}}
print("groups",len(groups),"projects",sum(len(g) for g in groups.values()),"cities",len({c for c,y in groups}))
assert (len(groups),sum(len(g) for g in groups.values()))==(67,425)
(out/"data.json").write_text(json.dumps(data,ensure_ascii=False,separators=(",",":")),encoding="utf8")
