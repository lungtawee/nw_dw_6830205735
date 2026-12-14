from pathlib import Path

import duckdb
import streamlit as st

DB_PATH = Path(__file__).resolve().parents[1] / "northwind_dw.duckdb"

st.title("คลังข้อมูล Northwind")
st.caption("รายชื่อตารางและจำนวนแถวอ่านจาก DuckDB โดยตรง")

with duckdb.connect(str(DB_PATH), read_only=True) as connection:
    schema_counts = connection.execute("""
        select table_schema, count(*) as table_count
        from information_schema.tables
        where table_schema in ('raw', 'main_staging', 'main_warehouse')
        group by table_schema
    """).fetchall()
    tables = connection.execute("""
        select table_schema, table_name, table_type
        from information_schema.tables
        where table_schema in ('raw', 'main_staging', 'main_warehouse')
        order by table_schema, table_name
    """).fetchdf()

    row_counts = []
    for schema_name, table_name in tables[
        ["table_schema", "table_name"]
    ].itertuples(index=False, name=None):
        schema_name = str(schema_name).replace('"', '""')
        table_name = str(table_name).replace('"', '""')
        count = connection.execute(
            f'SELECT COUNT(*) FROM "{schema_name}"."{table_name}"'
        ).fetchone()[0]
        row_counts.append(count)

counts = dict(schema_counts)
tables["row_count"] = row_counts
tables["layer"] = tables["table_schema"].map({
    "raw": "Raw",
    "main_staging": "Staging",
    "main_warehouse": "Warehouse",
})
display_tables = tables[["layer", "table_name", "table_type", "row_count"]]
display_tables.columns = ["ชั้นข้อมูล", "ชื่อตาราง", "ชนิด", "จำนวนแถว"]

st.subheader("ตารางในคลังข้อมูล")
raw_col, staging_col, warehouse_col = st.columns(3)

raw_col.metric("schema raw", f"{counts.get('raw', 0)} ตาราง")
staging_col.metric("schema staging", f"{counts.get('main_staging', 0)} ตาราง")
warehouse_col.metric("schema warehouse", f"{counts.get('main_warehouse', 0)} ตาราง")

st.subheader("รายละเอียดตาราง")
st.table(display_tables)