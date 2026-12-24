import argparse
import logging
from pathlib import Path

from google.cloud import bigquery

from flin.loader.loader import Loader

log = logging.getLogger(__name__)


def main():
    logging.basicConfig(
        format="%(asctime)s [%(levelname)s] %(name)s:%(lineno)d: %(message)s",
        datefmt="%Y/%m/%d %H:%M:%S",
    )

    parser = argparse.ArgumentParser(description="FLIN take home assignment")
    subparser = parser.add_subparsers(dest="command", required=True)

    upload = subparser.add_parser("upload", help="upload single file")
    upload.add_argument(
        "--file", required=True, help="path of .csv, .jsonl, .json, or .txt file")
    upload.add_argument(
        "--table_id", required=True, help="table destination in the format of project.dataset.table")

    upload_multi = subparser.add_parser(
        "upload-multi", help="upload multiple files")
    upload_multi.add_argument("--dir", required=True)

    args = parser.parse_args()
    client = bigquery.Client(location="asia-southeast2")

    match args.command:
        case "upload":
            loader = Loader(client=client, table_id=args.table_id)
            try:
                print(loader.load_file(path=Path(args.file)))

            except Exception:
                log.exception("unable to upload single file")

        case "upload-multi":
            for p in Path(args.dir).rglob("*"):
                if not p.is_file():
                    continue

                print(p)
                loader = Loader(
                    client=client, table_id="rumah-aya.flin.{}".format(p.stem))
                try:
                    print(loader.load_file(path=p))

                except Exception:
                    log.exception("unable to upload multiple files")


if __name__ == "__main__":
    main()
