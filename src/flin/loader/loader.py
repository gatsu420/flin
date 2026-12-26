import json
from pathlib import Path

from google.cloud import bigquery


class Loader:
    def __init__(self, client: bigquery.Client, table_id: str):
        self.client = client
        self.table_id = table_id

    def verify_extension(self, path: Path) -> bool:
        return path.suffix.lower() in (".csv", ".jsonl", ".json", ".txt")

    def load_file(self,  path: Path) -> str:
        if not self.verify_extension(path):
            return f"extension {path.suffix.lower()} is not supported"

        match path.suffix.lower():
            case ".csv":
                job = self.load_csv(path)
            case ".jsonl":
                job = self.load_jsonl(path)
            case ".json":
                job = self.load_json(path)
            case _:
                job = self.load_txt(path)

        try:
            job.result()
        except Exception as e:
            raise LoaderError("unable to load file") from e

        table = self.client.get_table(table=self.table_id)
        return f"table {table.table_id} has been uploaded to bigquery with {table.num_rows} rows"

    def set_job_config(self, **kwargs) -> bigquery.LoadJobConfig:
        config = bigquery.LoadJobConfig(
            write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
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
            # autodetect=autodetect,
            allow_quoted_newlines=True,
        )

        if path.stem == "crm_leads":
            columns = [
                "lead_id", "created_at", "full_name", "phone",
                "email", "country", "source_channel", "employer_name",
                "stated_income", "lead_status"
            ]
        elif path.stem == "lender_master":
            columns = [
                "lender_id", "canonical_name", "facility_type",
                "known_aliases", "afpi_platform_name"
            ]
        else:
            columns = None

        if columns is None:
            config.autodetect = True
        else:
            config.autodetect = False
            schema = []
            for c in columns:
                schema.append(bigquery.SchemaField(
                    c, bigquery.StandardSqlTypeNames.STRING))
            config.schema = schema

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
            raise LoaderError("object in file is not list")

        config = self.set_job_config(
            autodetect=True,
        )
        return self.client.load_table_from_json(
            json_rows=data, destination=self.table_id, job_config=config
        )

    def load_txt(
        self,
        path: Path,
    ) -> bigquery.job.LoadJob:
        rows = []
        with open(path, encoding="utf-8") as f:
            lines = f.readlines()
            for i in range(len(lines)):
                rows.append(
                    {"line_number": i+1, "text": lines[i].rstrip("\n")})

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


class LoaderError(Exception):
    pass
