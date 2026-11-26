from pathlib import Path
import duckdb

# Пути считаем от корня проекта, чтобы скрипт работал из любой папки
ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = ROOT / "data" / "raw"
DB_PATH = ROOT / "data" / "olist.db"


def table_name(csv_path: Path) -> str:
    """olist_orders_dataset.csv -> orders"""
    return csv_path.stem.replace("olist_", "").replace("_dataset", "")


def main() -> None:
    csv_files = sorted(RAW_DIR.glob("*.csv"))
    if not csv_files:
        raise SystemExit(f"CSV не найдены в {RAW_DIR}. Положите туда файлы Olist.")

    con = duckdb.connect(str(DB_PATH))

    for csv in csv_files:
        name = table_name(csv)
        con.execute(f"""
            CREATE OR REPLACE TABLE {name} AS
            SELECT * FROM read_csv_auto('{csv.as_posix()}')
        """)
        rows = con.execute(f"SELECT COUNT(*) FROM {name}").fetchone()[0]
        print(f"{name:<35} {rows:>9} строк")

    con.close()
    print(f"\nГотово: {DB_PATH}")


if __name__ == "__main__":
    main()