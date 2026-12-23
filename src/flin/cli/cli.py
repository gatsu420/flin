import argparse
import logging
from pathlib import Path

from google.cloud import bigquery

from flin.loader.loader import LoaderImpl

log = logging.getLogger(__name__)


def main():
    logging.basicConfig(
        format="%(asctime)s [%(levelname)s] %(name)s:%(lineno)d: %(message)s",
        datefmt="%Y/%m/%d %H:%M:%S",
    )

    parser = argparse.ArgumentParser(description="Upload a file to BigQuery")
    parser.add_argument(
        "--file", required=True, help="path of .csv, .jsonl, .json, or .txt file")
    parser.add_argument(
        "--table_id", required=True, help="table destination in the format of project.dataset.table")
    args = parser.parse_args()

    client = bigquery.Client(location="asia-southeast2")
    path = Path(args.file)
    loader = LoaderImpl(client=client, table_id=args.table_id)
    try:
        print(
            loader.load_file(
                client=client, path=path, table_id=args.table_id
            )
        )
    except Exception:
        log.exception("unable to upload file as table")


if __name__ == "__main__":
    main()
