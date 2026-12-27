# FLIN Take Home Assignment

This repo serves double capability: loading files as tables and building datamart models, both targeted to bigquery.

## Installation

Clone this repo

```
git clone git@github.com:gatsu420/flin.git
cd flin
```

Create venv to isolate package installation

```
python -m venv .venv
activate
```

Install all required packages (require uv)

```
uv sync
```

## Usage

1. Loading files as tables
   To do this for single file, we can do

   ```
   flin upload --file path/to/file.csv --table_id some-project.some_dataset.some_table
   ```

   To upload multiple files in nested folders, we can do

   ```
   flin upload-multi --dir path/to/file/collection
   ```

   For now, `upload-multi` only upload tables to hardcoded location, but this will still suffice for testing in local device.

2. Building datamart models
   This require standard dbt operations, so for example

   ```
   dbt run -s fact_application
   ```

   To build a model and its childrens, we can add `+` in the end of model name, so for example

   ```
   dbt run -s fact_application
   ```
