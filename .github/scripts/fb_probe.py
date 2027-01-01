"""Read-only probe: can this Firebase service account reach per-country user data?

Only list/get calls and SELECT queries with a byte cap. Nothing is written.
"""
import json
import os

from google.cloud import bigquery
from google.oauth2 import service_account

path = os.path.join(os.environ["RUNNER_TEMP"], "sa.json")
info = json.load(open(path))
project = info.get("project_id")
print("service account :", info.get("client_email"))
print("key project     :", project)

creds = service_account.Credentials.from_service_account_file(
    path,
    scopes=[
        "https://www.googleapis.com/auth/bigquery.readonly",
        "https://www.googleapis.com/auth/cloud-platform.read-only",
    ],
)

bq = bigquery.Client(project=project, credentials=creds)
print("\n=== datasets in", project, "===")
datasets = []
try:
    datasets = list(bq.list_datasets())
    print("datasets:", [d.dataset_id for d in datasets])
except Exception as e:
    print("ERROR listing datasets:", type(e).__name__, str(e))

analytics = [d.dataset_id for d in datasets if d.dataset_id.startswith("analytics_")]
print("analytics_* datasets:", analytics if analytics else "NONE")

for ds in datasets:
    try:
        tables = list(bq.list_tables(ds))
        print("   dataset", ds.dataset_id, "tables:", [t.table_id for t in tables][:25])
    except Exception as e:
        print("   ERROR listing tables in", ds.dataset_id, ":", type(e).__name__, str(e))

for ds in analytics:
    job_config = bigquery.QueryJobConfig(maximum_bytes_billed=2 * 1024**3)
    sql = f"""
        SELECT geo.country AS country,
               COUNT(DISTINCT user_pseudo_id) AS users
        FROM `{project}.{ds}.events_*`
        WHERE _TABLE_SUFFIX >= FORMAT_DATE('%Y%m%d', DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY))
        GROUP BY country
        ORDER BY users DESC
        LIMIT 20
    """
    print("\n=== country split, last 30 days,", ds, "===")
    try:
        rows = list(bq.query(sql, job_config=job_config).result())
        for r in rows:
            print("   ", r["country"], r["users"])
        if not rows:
            print("    no rows")
    except Exception as e:
        print("ERROR querying:", type(e).__name__, str(e))
