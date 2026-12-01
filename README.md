python3 -m venv dbt-env
source dbt-env/bin/activate
export SNOWFLAKE_PASSWORD=""
dbt deps
dbt debug --profiles-dir .
dbt seed  --profiles-dir .
dbt build --profiles-dir .
dbt docs generate --profiles-dir .
dbt docs serve --profiles-dir .