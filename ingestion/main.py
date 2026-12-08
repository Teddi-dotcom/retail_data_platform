import argparse

from full_load import full_load
from incremental_load import incremental_load


def main():

    parser = argparse.ArgumentParser()

    parser.add_argument(
        "--mode",
        choices=["full", "incremental"],
        required=True
    )

    args = parser.parse_args()

    if args.mode == "full":
        full_load()

    else:
        incremental_load()


if __name__ == "__main__":
    main()