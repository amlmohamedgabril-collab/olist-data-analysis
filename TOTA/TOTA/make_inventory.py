import pandas as pd, glob, os

rows = []
for f in sorted(glob.glob("01_RAW/*.csv")):
    df = pd.read_csv(f)
    rows.append({
        "file": os.path.basename(f),
        "rows": len(df),
        "n_columns": len(df.columns),
        "columns_and_types": ", ".join(f"{c}:{t}" for c, t in df.dtypes.astype(str).items()),
    })

pd.DataFrame(rows).to_csv("04_DOCS/data_inventory.csv", index=False)
print("Done:", len(rows), "files")