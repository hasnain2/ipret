# ipret - dbt + Snowflake (Bronze / Silver / Gold)

```
python -m venv dbt-env
.\dbt-env\Scripts\Activate.ps1          # Windows (PowerShell)
pip install dbt-snowflake
$env:SNOWFLAKE_PASSWORD = "..."
dbt deps
dbt debug --profiles-dir .
dbt seed  --profiles-dir .
dbt build --profiles-dir .               # staging, snapshots, silver, gold + tests in DAG order
dbt docs generate --profiles-dir .
dbt docs serve --profiles-dir .
```
First run alternative: `dbt run --select staging` > `dbt snapshot` > `dbt run` > `dbt test`.
