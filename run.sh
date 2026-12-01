#!/usr/bin/env bash
# Runs the whole iPret dbt pipeline: Bronze -> Silver -> Gold, then opens the docs.
# Usage: ./run.sh
set -euo pipefail

# Always run from the project folder, wherever the script is called from
cd "$(dirname "$0")"

# 1. Python virtual environment
if [ ! -d dbt-env ]; then
    echo ">> Creating virtual environment dbt-env"
    python3 -m venv dbt-env
fi
source dbt-env/bin/activate

# 2. Install dbt only if it is not already available
if ! command -v dbt >/dev/null 2>&1; then
    echo ">> Installing dbt-snowflake"
    pip install dbt-snowflake
fi

# 3. Snowflake password (asked once, never stored)
if [ -z "${SNOWFLAKE_PASSWORD:-}" ]; then
    read -r -s -p "Snowflake password: " SNOWFLAKE_PASSWORD
    echo
fi
export SNOWFLAKE_PASSWORD

# 4. Pipeline
echo ">> dbt deps";          dbt deps          --profiles-dir .
echo ">> dbt debug";         dbt debug         --profiles-dir .
echo ">> dbt seed";          dbt seed          --profiles-dir .
echo ">> dbt build";         dbt build         --profiles-dir .
echo ">> dbt docs generate"; dbt docs generate --profiles-dir .

# 5. Documentation site (stop with Ctrl+C)
#    Stop a docs server left over from a previous run, otherwise the port is busy
if pkill -f "dbt docs serve" 2>/dev/null; then
    echo ">> Stopped previous dbt docs server"
    sleep 1
fi
echo ">> dbt docs serve on http://localhost:8080 (Ctrl+C to stop)"
dbt docs serve --profiles-dir .
