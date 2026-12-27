import unittest
from dataclasses import dataclass
from pathlib import Path
from unittest.mock import Mock

from google.cloud import bigquery

from src.flin.loader.loader import Loader


class TestLoaderImpl(unittest.TestCase):
    def test_verify_extension(self):
        @dataclass
        class Case:
            name: str
            path: Path
            expected_result: bool

        cases = [
            Case(
                name="extension is not supported",
                path=Path("some-file.qq"),
                expected_result=False
            ),
            Case(
                name="extension is supported",
                path=Path("some-file.csv"),
                expected_result=True
            )
        ]

        for c in cases:
            with self.subTest(c.name):
                loader = Loader(client=Mock(
                    bigquery.Client), table_id="some-project.some_dataset.some_table")
                result = loader.verify_extension(c.path)
                self.assertEqual(result, c.expected_result)

    def test_set_job_config(self):
        @dataclass
        class Case:
            name: str
            kwargs: dict
            expected_config_attr: dict

        cases = [
            Case(
                name="no kwargs",
                kwargs={},
                expected_config_attr={
                    "write_disposition": bigquery.WriteDisposition.WRITE_TRUNCATE,
                }
            ),
            Case(
                name="overwritten kwargs",
                kwargs={
                    "write_disposition": bigquery.WriteDisposition.WRITE_APPEND,
                },
                expected_config_attr={
                    "write_disposition": bigquery.WriteDisposition.WRITE_APPEND,
                }
            ),
            Case(
                name="one or more kwargs",
                kwargs={
                    "source_format": bigquery.SourceFormat.CSV,
                },
                expected_config_attr={
                    "write_disposition": bigquery.WriteDisposition.WRITE_TRUNCATE,
                    "source_format": bigquery.SourceFormat.CSV
                }
            )
        ]

        for c in cases:
            with self.subTest(c.name):
                loader = Loader(client=Mock(
                    bigquery.Client), table_id="some-project.some_dataset.some_table")
                config = loader.set_job_config(**c.kwargs)
                for k, v in c.expected_config_attr.items():
                    self.assertEqual(v, config.__getattribute__(k))
