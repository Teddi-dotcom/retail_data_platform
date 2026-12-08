import logging

import pandas as pd
from sqlalchemy import text

from connection import get_source_engine, get_target_engine
from incremental_load import TABLES, connect_with_retry, upsert


def full_load():

    source = get_source_engine()
    target = get_target_engine()

    total_rows = 0

    logging.info("Starting full ingestion")

    try:
        with connect_with_retry(source) as source_conn:
            with connect_with_retry(target) as conn:
                with conn.begin():

                    for table in TABLES:

                        logging.info(f"Extracting {table}")

                        conn.execute(text(
                            f"TRUNCATE TABLE staging.{table}"
                        ))

                        chunks = pd.read_sql(
                            text(f"SELECT * FROM shop.{table}"),
                            source_conn.execution_options(
                                stream_results=True
                            ),
                            chunksize=1000,
                            coerce_float=False
                        )

                        rows_loaded = 0

                        for df in chunks:

                            if df.empty:
                                continue

                            df.to_sql(
                                name=table,
                                con=conn,
                                schema="staging",
                                if_exists="append",
                                index=False,
                                method=upsert
                            )

                            rows_loaded += len(df)

                        conn.execute(text(f"""
                            UPDATE audit.watermarks
                            SET last_updated = (
                                SELECT MAX(updated_at)
                                FROM staging.{table}
                            )
                            WHERE table_name = :table
                        """), {"table": table})

                        total_rows += rows_loaded

                        logging.info(
                            f"{table}: {rows_loaded} rows loaded"
                        )

        logging.info(f"Total rows loaded: {total_rows}")
        logging.info("Full ingestion completed successfully")

    except Exception:
        logging.exception("Full ingestion failed")
        raise

    finally:
        source.dispose()
        target.dispose()


if __name__ == "__main__":
    full_load()