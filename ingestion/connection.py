import os
from pathlib import Path
from dotenv import load_dotenv
from sqlalchemy import create_engine, URL, text

# Load environment variables
load_dotenv(Path(__file__).resolve().parents[1] / ".env")


# Source database connection
def get_source_engine():
    url = URL.create(
        drivername="postgresql+psycopg2",
        username=os.getenv("SOURCE_USER"),
        password=os.getenv("SOURCE_PASSWORD"),
        host=os.getenv("SOURCE_HOST"),
        port=int(os.getenv("SOURCE_PORT")),
        database=os.getenv("SOURCE_DATABASE"),
        query={"sslmode": "require"}
    )

    return create_engine(url, pool_pre_ping=True)


# Destination database connection
def get_target_engine():
    url = URL.create(
        drivername="postgresql+psycopg2",
        username=os.getenv("TARGET_USER"),
        password=os.getenv("TARGET_PASSWORD"),
        host=os.getenv("TARGET_HOST"),
        port=int(os.getenv("TARGET_PORT")),
        database=os.getenv("TARGET_DATABASE")
    )

    return create_engine(url, pool_pre_ping=True)


# Test both database connections
if __name__ == "__main__":

    databases = {
        "Supabase": get_source_engine,
        "Local warehouse": get_target_engine
    }

    for name, engine_function in databases.items():
        try:
            engine = engine_function()

            with engine.connect() as conn:
                conn.execute(text("SELECT 1"))

            print(f"{name}: Connection successful")

        except Exception as error:
            print(f"{name}: Connection failed")
            print(error)