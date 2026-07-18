"""Convert the official CDPH enforcement-action XLSX to a lossless CSV.

The source workbook is retained unchanged in data/raw. This converter uses the
bundled workspace Python (pandas + openpyxl) because the project ingestion
script accepts CSV files.

Usage:
  <bundled-python> scripts/extract_health_facility_enforcement.py
"""

from pathlib import Path

import pandas as pd


ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "data" / "raw" / "health_facility_enforcement_actions_1997_2024.xlsx"
DICTIONARY = ROOT / "data" / "raw" / "health_facility_enforcement_data_dictionary.xlsx"
OUTPUT = ROOT / "data" / "raw" / "health_facility_enforcement_actions_1997_2024.csv"

EXPECTED_COLUMNS = [
    "FACID",
    "FACILITY_NAME",
    "PENALTY_ISSUE_DATE",
    "PENALTY_NUMBER",
    "PENALTY_TYPE",
    "TOTAL_AMOUNT_INITIAL",
    "TOTAL_AMOUNT_DUE_FINAL",
    "TOTAL_COLLECTED_AMOUNT",
    "TOTAL_BALANCE_DUE",
    "SFY",
]


def main() -> None:
    dictionary = pd.read_excel(DICTIONARY, sheet_name="DATA DICTIONARY", engine="openpyxl")
    string_columns = dictionary.loc[
        dictionary["FORMAT"].str.strip().eq("String"), "VARIABLE"
    ].tolist()
    frame = pd.read_excel(
        SOURCE,
        sheet_name="Sheet1",
        engine="openpyxl",
        dtype={column: "string" for column in string_columns},
    )
    missing = [column for column in EXPECTED_COLUMNS if column not in frame.columns]
    if missing:
        raise ValueError(f"source schema changed; missing columns: {missing}")

    # The dictionary explicitly defines FACID as a nine-digit identifier.
    frame["FACID"] = frame["FACID"].str.replace(r"\.0$", "", regex=True).str.zfill(9)
    if not frame["FACID"].str.len().eq(9).all():
        raise ValueError("FACID contains values that cannot be represented as nine digits")

    frame.to_csv(OUTPUT, index=False, date_format="%Y-%m-%d")
    print(f"wrote {OUTPUT.relative_to(ROOT)}: {len(frame):,} rows x {len(frame.columns)} columns")
    print(f"FACID non-null: {frame['FACID'].notna().sum():,}")
    print(f"penalty issue dates: {frame['PENALTY_ISSUE_DATE'].min()} through {frame['PENALTY_ISSUE_DATE'].max()}")


if __name__ == "__main__":
    main()
