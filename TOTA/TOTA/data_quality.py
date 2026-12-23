import pandas as pd, glob, os

report = []
for f in sorted(glob.glob("01_RAW/*.csv")):
    df = pd.read_csv(f)
    nulls = df.isnull().sum()
    null_cols = ", ".join(f"{col}:{cnt}" for col, cnt in nulls[nulls > 0].items())
    
    report.append({
        "file": os.path.basename(f),
        "rows": len(df),
        "duplicates": df.duplicated().sum(),
        "null_columns": null_cols if null_cols else "Clean (No Nulls)"
    })

pd.DataFrame(report).to_csv("04_DOCS/data_quality.csv", index=False)
print("Done! Quality report saved.")