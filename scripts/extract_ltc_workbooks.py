"""Convert official HCAI/CDPH LTC workbooks to analysis-ready CSV files.

Original workbooks remain unchanged in data/raw. Run with the bundled workspace
Python because pandas/openpyxl are not project dependencies:

  <bundled-python> scripts/extract_ltc_workbooks.py

Outputs:
  data/raw/ltc_financial_selected_2024.csv
  data/raw/ltc_financial_selected_2022.csv
  data/raw/ltc_ownership_relationships_2024.csv
  data/raw/ltc_related_party_transactions_2024.csv
  data/raw/licensed_facility_crosswalk_oct2024.csv
"""

from pathlib import Path

import pandas as pd


ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw"


def excel_column_index(label: str) -> int:
    """Return a one-based Excel column index without openpyxl's ZZZ limit."""
    value = 0
    for character in label.upper():
        if not "A" <= character <= "Z":
            raise ValueError(f"invalid Excel column label: {label!r}")
        value = value * 26 + ord(character) - ord("A") + 1
    return value


def clean_identifier(series: pd.Series, width: int | None = None) -> pd.Series:
    cleaned = series.astype("string").str.strip().str.replace(r"\.0$", "", regex=True)
    cleaned = cleaned.mask(cleaned.isin(["", "nan", "None", "<NA>"]))
    if width is not None:
        numeric = cleaned.str.fullmatch(r"\d+").fillna(False)
        cleaned.loc[numeric] = cleaned.loc[numeric].str.zfill(width)
    return cleaned


def extract_selected(source_name: str, output_name: str) -> pd.DataFrame:
    source = RAW / source_name
    frame = pd.read_excel(
        source,
        dtype={"FAC_NO": "string", "MCAL_PRO#": "string", "ZIP_CODE": "string"},
        engine="openpyxl",
    )
    frame["FAC_NO"] = clean_identifier(frame["FAC_NO"], 9)
    frame["MCAL_PRO#"] = clean_identifier(frame["MCAL_PRO#"])
    frame["ZIP_CODE"] = clean_identifier(frame["ZIP_CODE"])
    output = RAW / output_name
    frame.to_csv(output, index=False, date_format="%Y-%m-%d")
    print(f"wrote {output.relative_to(ROOT)}: {len(frame):,} rows x {len(frame.columns)} columns")
    return frame


def extract_crosswalk() -> pd.DataFrame:
    source = RAW / "licensed_facility_crosswalk_oct2024.xlsx"
    frame = pd.read_excel(source, dtype="string", engine="openpyxl")
    for column in ["ELMS_FACID", "PERM_ID", "HCAI_ID", "ASPEN_FACID", "CCN", "NPI", "ELMS_PARENT_FACID"]:
        if column in frame:
            frame[column] = clean_identifier(frame[column], 9 if column in {"ELMS_FACID", "HCAI_ID", "ELMS_PARENT_FACID"} else None)
    output = RAW / "licensed_facility_crosswalk_oct2024.csv"
    frame.to_csv(output, index=False)
    print(f"wrote {output.relative_to(ROOT)}: {len(frame):,} rows x {len(frame.columns)} columns")
    return frame


def extract_ownership_relationships() -> pd.DataFrame:
    source = RAW / "ltc_complete_2024_submitted.xlsx"
    labels = pd.read_excel(
        RAW / "ltc_2024_page_column_line_crosswalk.xlsx",
        sheet_name="PCL Labels 2024",
        engine="openpyxl",
    )
    labels = labels.loc[labels["EXCEL"].notna()].copy()
    labels["EXCEL"] = labels["EXCEL"].astype(str).str.strip()
    valid_excel = labels["EXCEL"].str.fullmatch(r"[A-Za-z]+")
    labels = labels.loc[valid_excel].copy()
    labels["zero_based_column"] = labels["EXCEL"].map(excel_column_index) - 1

    base_columns = {
        0: "facility_id",
        1: "report_end_date",
        2: "facility_legal_name",
        3: "state_license_number",
        4: "medi_cal_provider_number",
        5: "facility_dba",
        7: "facility_address",
        8: "facility_city",
        9: "facility_zip",
        13: "administrator",
    }
    wanted_labels = {
        "What_type_of_multiple-ownership_relationship?": "parent_relationship",
        "Parent_organization_name": "parent_name",
        "Parent_organization_address": "parent_address",
        "Parent_organization_City": "parent_city",
        "Parent_organization_State": "parent_state",
        "Parent_organization_Zip_Code": "parent_zip",
    }
    selected_columns = dict(base_columns)
    for source_label, output_label in wanted_labels.items():
        match = labels.loc[labels["DATA FILE COLUMN LABEL"].eq(source_label), "zero_based_column"]
        if len(match) != 1:
            raise ValueError(f"expected one column for {source_label}, found {len(match)}")
        selected_columns[int(match.iloc[0])] = output_label

    owner_rows = labels[
        labels["DATA FILE COLUMN LABEL"].astype(str).str.startswith("Name_of_owner_with_5%_or_more_equity")
    ].copy()
    owner_column_names: dict[int, str] = {}
    for sequence, (_, row) in enumerate(owner_rows.sort_values("zero_based_column").iterrows(), start=1):
        index = int(row["zero_based_column"])
        label = f"owner_{sequence:02d}"
        selected_columns[index] = label
        owner_column_names[index] = label

    indices = sorted(selected_columns)
    frame = pd.read_excel(
        source,
        sheet_name="LTC 2024",
        header=None,
        skiprows=5,
        usecols=indices,
        dtype="string",
        engine="openpyxl",
    )
    frame.columns = [selected_columns[int(column)] for column in frame.columns]
    frame["facility_id"] = clean_identifier(frame["facility_id"], 9)
    frame["state_license_number"] = clean_identifier(frame["state_license_number"])
    frame["medi_cal_provider_number"] = clean_identifier(frame["medi_cal_provider_number"])
    frame["facility_zip"] = clean_identifier(frame["facility_zip"])
    frame["parent_zip"] = clean_identifier(frame["parent_zip"])

    base = [
        "facility_id", "report_end_date", "facility_legal_name", "facility_dba",
        "state_license_number", "medi_cal_provider_number", "facility_address",
        "facility_city", "facility_zip", "administrator",
    ]
    parent = frame.loc[frame["parent_name"].notna(), base + [
        "parent_relationship", "parent_name", "parent_address", "parent_city",
        "parent_state", "parent_zip",
    ]].copy()
    parent = parent.rename(columns={
        "parent_name": "related_name",
        "parent_address": "related_address",
        "parent_city": "related_city",
        "parent_state": "related_state",
        "parent_zip": "related_zip",
    })
    parent["relationship_type"] = "parent_organization"
    parent["relationship_detail"] = parent.pop("parent_relationship")

    owner_columns = list(owner_column_names.values())
    owners = frame[base + owner_columns].melt(
        id_vars=base,
        value_vars=owner_columns,
        var_name="relationship_detail",
        value_name="related_name",
    )
    owners = owners.loc[owners["related_name"].notna()].copy()
    owners["relationship_type"] = "owner_5pct_or_more"
    owners["related_address"] = pd.NA
    owners["related_city"] = pd.NA
    owners["related_state"] = pd.NA
    owners["related_zip"] = pd.NA

    columns = base + [
        "relationship_type", "relationship_detail", "related_name",
        "related_address", "related_city", "related_state", "related_zip",
    ]
    relationships = pd.concat([parent[columns], owners[columns]], ignore_index=True)
    relationships = relationships.drop_duplicates()
    output = RAW / "ltc_ownership_relationships_2024.csv"
    relationships.to_csv(output, index=False)
    print(f"wrote {output.relative_to(ROOT)}: {len(relationships):,} relationship rows")
    return relationships


def extract_related_party_transactions() -> pd.DataFrame:
    """Extract Page 10.4 lines 30-99 from the 8,755-column complete filing."""
    source = RAW / "ltc_complete_2024_submitted.xlsx"
    labels = pd.read_excel(
        RAW / "ltc_2024_page_column_line_crosswalk.xlsx",
        sheet_name="PCL Labels 2024",
        engine="openpyxl",
    )
    labels = labels.loc[labels["EXCEL"].notna()].copy()
    labels["EXCEL"] = labels["EXCEL"].astype(str).str.strip()
    labels = labels.loc[labels["EXCEL"].str.fullmatch(r"[A-Za-z]+")].copy()
    labels["zero_based_column"] = labels["EXCEL"].map(excel_column_index) - 1
    # The label workbook contains forward-looking columns beyond this submitted
    # extract's 8,755-column schema; ignore those absent columns.
    labels = labels.loc[labels["zero_based_column"] < 8755].copy()

    fields = {
        1: "related_party_name",
        3: "goods_services_description",
        4: "also_serves_nonrelated_parties",
        5: "nonrelated_parties_percentage",
        7: "transaction_amount",
        8: "healthcare_transaction_amount",
        9: "adjustment_amount",
        10: "healthcare_adjustment_amount",
        11: "amount_claimed",
    }
    selected_columns = {
        0: "facility_id",
        1: "report_end_date",
        2: "facility_legal_name",
        5: "facility_dba",
    }
    transaction_columns: dict[int, dict[str, int]] = {}
    for line in range(30, 100):
        transaction_columns[line] = {}
        for form_column, output_name in fields.items():
            pcl = f"P10.4_C{form_column}_L{line}"
            match = labels.loc[labels["PCL"].eq(pcl), "zero_based_column"]
            if len(match) == 0:
                continue
            if len(match) != 1:
                raise ValueError(f"expected at most one column for {pcl}, found {len(match)}")
            index = int(match.iloc[0])
            selected_columns[index] = f"line_{line}_{output_name}"
            transaction_columns[line][output_name] = index

    indices = sorted(selected_columns)
    frame = pd.read_excel(
        source,
        sheet_name="LTC 2024",
        header=None,
        skiprows=5,
        usecols=indices,
        dtype="string",
        engine="openpyxl",
    )
    frame.columns = [selected_columns[int(column)] for column in frame.columns]
    frame["facility_id"] = clean_identifier(frame["facility_id"], 9)

    base = ["facility_id", "report_end_date", "facility_legal_name", "facility_dba"]
    pieces = []
    for line, line_fields in transaction_columns.items():
        source_names = [f"line_{line}_{name}" for name in line_fields]
        piece = frame[base + source_names].copy()
        piece = piece.rename(columns={f"line_{line}_{name}": name for name in line_fields})
        for output_name in fields.values():
            if output_name not in piece:
                piece[output_name] = pd.NA
        piece.insert(4, "transaction_line", line)
        has_data = piece["related_party_name"].notna() | piece["transaction_amount"].notna()
        pieces.append(piece.loc[has_data])

    transactions = pd.concat(pieces, ignore_index=True).drop_duplicates()
    for column in [
        "nonrelated_parties_percentage", "transaction_amount",
        "healthcare_transaction_amount", "adjustment_amount",
        "healthcare_adjustment_amount", "amount_claimed",
    ]:
        cleaned = transactions[column].astype("string").str.replace("$", "", regex=False)
        cleaned = cleaned.str.replace(",", "", regex=False)
        cleaned = cleaned.str.replace(r"^\((.*)\)$", r"-\1", regex=True)
        transactions[column] = pd.to_numeric(cleaned, errors="coerce")

    output = RAW / "ltc_related_party_transactions_2024.csv"
    transactions.to_csv(output, index=False, date_format="%Y-%m-%d")
    print(f"wrote {output.relative_to(ROOT)}: {len(transactions):,} transaction rows")
    return transactions


def main() -> None:
    selected_2024 = extract_selected("ltc_selected_2024_submitted.xlsx", "ltc_financial_selected_2024.csv")
    selected_2022 = extract_selected("ltc_selected_2022_audited.xlsx", "ltc_financial_selected_2022.csv")
    crosswalk = extract_crosswalk()
    relationships = extract_ownership_relationships()
    related_transactions = extract_related_party_transactions()
    print(f"2024 facilities: {selected_2024['FAC_NO'].nunique():,}")
    print(f"2022 facilities: {selected_2022['FAC_NO'].nunique():,}")
    print(f"crosswalk HCAI IDs: {crosswalk['HCAI_ID'].nunique(dropna=True):,}")
    print(f"facilities with ownership relationships: {relationships['facility_id'].nunique():,}")
    print(f"facilities with related-party transactions: {related_transactions['facility_id'].nunique():,}")


if __name__ == "__main__":
    main()
