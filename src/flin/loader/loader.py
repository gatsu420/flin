import json
from pathlib import Path

from google.cloud import bigquery


class LoaderImpl:
    def __init__(self, client: bigquery.Client, table_id: str):
        self.client = client
        self.table_id = table_id

    def load_file(self, client: bigquery.Client, path: Path, table_id: str) -> str:
        match path.suffix.lower():
            case ".csv":
                job = self.load_csv(path)
            case ".jsonl":
                job = self.load_jsonl(path)
            case ".json":
                job = self.load_json(path)
            case ".txt":
                job = self.load_txt(path)
            case _:
                raise SystemExit(
                    f"unsupported file type: {path.suffix.lower()}")

        job.result()
        table = client.get_table(table=table_id)
        return f"table {table.table_id} has been uploaded to bigquery with {table.num_rows} rows"

    def set_job_config(self, **kwargs) -> bigquery.LoadJobConfig:
        config = bigquery.LoadJobConfig(
            write_disposition=bigquery.WriteDisposition.WRITE_EMPTY,
        )
        for k, v in kwargs.items():
            setattr(config, k, v)

        return config

    def load_csv(
        self,
        path: Path,
    ) -> bigquery.job.LoadJob:
        config = self.set_job_config(
            source_format=bigquery.SourceFormat.CSV,
            skip_leading_rows=1,
            autodetect=True,
            allow_quoted_newlines=True,
        )
        with open(path, "rb") as f:
            return self.client.load_table_from_file(
                file_obj=f, destination=self.table_id, job_config=config
            )

    def load_jsonl(
        self,
        path: Path,
    ) -> bigquery.job.LoadJob:
        config = self.set_job_config(
            source_format=bigquery.SourceFormat.NEWLINE_DELIMITED_JSON,
            autodetect=True,
        )
        with open(path, "rb") as f:
            return self.client.load_table_from_file(
                file_obj=f, destination=self.table_id, job_config=config
            )

    def load_json(
        self,
        path: Path,
    ) -> bigquery.job.LoadJob:
        with open(path, encoding="utf-8") as f:
            data = json.load(f)

        if not isinstance(data, list):
            raise TypeError("malformed JSON file")

        config = self.set_job_config(
            autodetect=True,
        )
        return self.client.load_table_from_json(
            json_rows=[data], destination=self.table_id, job_config=config
        )

    def load_txt(
        self,
        path: Path,
    ) -> bigquery.job.LoadJob:
        rows = []
        with open(path, encoding="utf-8") as f:
            lines = f.readlines()
            for i in range(len(lines)):
                rows.append({"line_number": i, "text": lines[i].rstrip("\n")})

        config = self.set_job_config(
            schema=[
                bigquery.SchemaField(
                    "line_number", bigquery.StandardSqlTypeNames.INT64
                ),
                bigquery.SchemaField(
                    "text", bigquery.StandardSqlTypeNames.STRING),
            ],
        )
        return self.client.load_table_from_json(
            json_rows=rows, destination=self.table_id, job_config=config
        )
