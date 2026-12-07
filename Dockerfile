FROM apache/airflow:2.10.4

RUN pip install --no-cache-dir \
    dbt-postgres \
    pandas \
    sqlalchemy \
    psycopg2-binary \
    requests