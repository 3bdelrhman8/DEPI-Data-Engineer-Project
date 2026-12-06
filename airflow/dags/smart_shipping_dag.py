from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator

default_args = {
    "owner": "abdelrahman",
    "depends_on_past": False,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

with DAG(
    dag_id="smart_shipping_pipeline",
    default_args=default_args,
    description="Smart Shipping End-to-End ETL and dbt Pipeline",
    schedule="@daily",
    start_date=datetime(2026, 1, 1),
    catchup=False,
    tags=["smart_shipping", "etl", "dbt"],
) as dag:

    validate_csv = BashOperator(
        task_id="validate_csv_data",
        bash_command="cd /opt/airflow/src && python 00_csv_validation_and_metadata.py",
    )

    ingest_weather = BashOperator(
        task_id="ingest_weather_data",
        bash_command="cd /opt/airflow/src && python 01_weather_data_ingestion.py",
    )

    load_postgres = BashOperator(
        task_id="load_to_postgres",
        bash_command="cd /opt/airflow/src && python 02_load_to_postgres.py",
    )

    dbt_run = BashOperator(
        task_id="dbt_run_models",
        bash_command="cd /opt/airflow/dbt && dbt run --profiles-dir /opt/airflow/dbt",
    )

    dbt_test = BashOperator(
        task_id="dbt_test_quality",
        bash_command="cd /opt/airflow/dbt && dbt test --profiles-dir /opt/airflow/dbt",
    )

    validate_csv >> ingest_weather >> load_postgres >> dbt_run >> dbt_test