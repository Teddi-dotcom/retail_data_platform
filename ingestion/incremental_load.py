import logging
import time
from pathlib import Path

import pandas as pd
from sqlalchemy import text
from sqlalchemy.exc import OperationalError
from sqlalchemy.dialects.postgresql import insert

from connection import get_source_engine, get_target_engine


# Logging
LOG_DIR = Path(__file__).resolve().parents[1] / "logs"
LOG_DIR.mkdir(exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s",
    handlers=[
        logging.FileHandler(LOG_DIR / "incremental_load.log"),
        logging.StreamHandler()
    ]
)


# Tables and primary keys
TABLES = {
    "categories": "category_id",
    "products": "product_id",
    "customers": "customer_id",
    "addresses": "address_id",
    "orders": "order_id",
    "order_items": "order_item_id",
    "payments": "payment_id"
}

FULL_LOAD = ["categories", "products"]


# Retry database connections
def connect_with_retry(engine):

    for attempt in range(1, 4):
        try:
            return engine.connect()

        except OperationalError:
            logging.warning(
                f"Connection failed. Attempt {attempt}/3"
            )

            if attempt == 3:
                raise

            time.sleep(5)


# Insert or update existing records
def upsert(table, conn, keys, data_iter):

    rows = [
        dict(zip(keys, row))
        for row in data_iter
    ]

    if not rows:
        return 0

    pk = TABLES[table.name]

    stmt = insert(table.table).values(rows)

    stmt = stmt.on_conflict_do_update(
        index_elements=[pk],
        set_={
            col: stmt.excluded[col]
            for col in keys
            if col != pk
        }
    )

    result = conn.execute(stmt)

    return result.rowcount


# Main ingestion function
def incremental_load():

    source = get_source_engine()
    target = get_target_engine()

    total_read = 0
    total_loaded = 0

    logging.info("Pipeline started")

    try:
        with connect_with_retry(source) as source_conn:
            with connect_with_retry(target) as conn:
                with conn.begin():

                    for table in TABLES:

                        logging.info(f"Processing {table}")

                        params = {}

                        if table in FULL_LOAD:

                            query = text(
                                f"SELECT * FROM shop.{table}"
                            )

                            conn.execute(text(
                                f"TRUNCATE TABLE staging.{table}"
                            ))

                        else:

                            watermark = conn.execute(
                                text("""
                                    SELECT last_updated
                                    FROM audit.watermarks
                                    WHERE table_name = :table
                                """),
                                {"table": table}
                            ).scalar_one()

                            query = text(f"""
                                SELECT *
                                FROM shop.{table}
                                WHERE updated_at > :watermark
                                ORDER BY updated_at
                            """)

                            params = {
                                "watermark": watermark
                            }

                        chunks = pd.read_sql(
                            query,
                            source_conn.execution_options(
                                stream_results=True
                            ),
                            params=params,
                            chunksize=1000,
                            coerce_float=False
                        )

                        rows_read = 0
                        rows_loaded = 0

                        for df in chunks:

                            if df.empty:
                                continue

                            rows_read += len(df)

                            loaded = df.to_sql(
                                name=table,
                                con=conn,
                                schema="staging",
                                if_exists="append",
                                index=False,
                                method=upsert
                            )

                            rows_loaded += loaded

                        if table not in FULL_LOAD:

                            conn.execute(
                                text(f"""
                                    UPDATE audit.watermarks
                                    SET last_updated = (
                                        SELECT MAX(updated_at)
                                        FROM staging.{table}
                                    )
                                    WHERE table_name = :table
                                """),
                                {"table": table}
                            )

                        total_read += rows_read
                        total_loaded += rows_loaded

                        logging.info(
                            f"{table}: "
                            f"{rows_read} read, "
                            f"{rows_loaded} loaded"
                        )

        logging.info(f"Total rows read: {total_read}")
        logging.info(f"Total rows loaded: {total_loaded}")
        logging.info("Pipeline completed successfully")

    except Exception:
        logging.exception("Pipeline failed")
        raise

    finally:
        source.dispose()
        target.dispose()


if __name__ == "__main__":
    incremental_load()