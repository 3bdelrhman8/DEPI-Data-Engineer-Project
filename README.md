# Smart Shipping Platform

![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white)
![Apache Airflow](https://img.shields.io/badge/Apache%20Airflow-017CEE?logo=apacheairflow&logoColor=white)
![dbt](https://img.shields.io/badge/dbt-FF694B?logo=dbt&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?logo=powerbi&logoColor=black)
![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)

An end-to-end **Data Engineering & Logistics Analytics** pipeline built as a **DEPI (Digital Egypt Pioneers Initiative)** project. The platform analyzes the impact of weather conditions on shipping delays in Brazilian e-commerce logistics using **Olist** order data combined with weather API data.

---

## Pipeline Architecture

The pipeline follows a containerized **ELT** workflow orchestrated with Apache Airflow and Docker:

**CSV Data & Weather API** → **PostgreSQL (`raw`)** → **dbt (`staging` & `marts` + Data Tests)** → **Power BI Dashboard**

1. **Ingestion & Validation (`src/`, `data/raw/`):** Loads raw Olist e-commerce datasets and fetches weather data via API with idempotent PostgreSQL loading.
2. **Data Warehouse Setup (`sql/`):** Provisions the PostgreSQL warehouse schemas and base structures.
3. **Transformation & Testing (`dbt/`):** Models raw tables into clean `staging` views and analytics-ready `marts` (star/galaxy schema with `fact_orders`, `fact_weather`, and dimension tables), validated with dbt data tests.
4. **Orchestration (`airflow/dags/`, `Dockerfile`, `docker-compose.yaml`):** Schedules and runs the `smart_shipping_pipeline` DAG end-to-end inside Docker containers.
5. **Visualization (`Power bi/`):** Interactive Power BI dashboard analyzing shipping performance, delivery delays, and weather correlations.

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Language** | Python, SQL |
| **Orchestration** | Apache Airflow |
| **Transformation & Modeling** | dbt (Data Build Tool) |
| **Data Warehouse** | PostgreSQL |
| **Containerization** | Docker, Docker Compose |
| **Analytics & BI** | Power BI |

---

## Repository Structure

```text
DEPI-Data-Engineer-Project/
├── airflow/
│   └── dags/
├── assets/
│   ├── RunAirflow.png
│   └── Smart Shipping Logistics Dashboard.png
├── data/
│   └── raw/
├── dbt/
├── docs/
│   ├── Smart_Shipping_DEPI_Presentation.html
│   ├── Smart_Shipping_Final_Project_Documentation.pdf
│   └── Smart_Shipping_One_Slide_Infographic.pdf
├── Power bi/
├── sql/
├── src/
├── .gitattributes
├── .gitignore
├── Dockerfile
├── docker-compose.yaml
├── LICENSE
└── README.md
```

---

## Screenshots

### Airflow Pipeline Execution
![Apache Airflow DAG Run](assets/RunAirflow.png)

### Power BI Dashboard
![Smart Shipping Logistics Dashboard](assets/Smart%20Shipping%20Logistics%20Dashboard.png)

---

## Getting Started

1. **Clone the repository:**
   ```bash
   git clone [https://github.com/3bdelrhman8/DEPI-Data-Engineer-Project.git](https://github.com/3bdelrhman8/DEPI-Data-Engineer-Project.git)
   cd DEPI-Data-Engineer-Project
   ```

2. **Initialize the PostgreSQL Data Warehouse:**
   Run the SQL setup script(s) inside the `sql/` directory against your PostgreSQL instance.

3. **Start the containerized environment:**
   ```bash
   docker compose up -d --build
   ```

4. **Run the pipeline:**
   Open the Apache Airflow web UI, unpause, and trigger the `smart_shipping_pipeline` DAG.

5. **Explore the dashboard:**
   Open the `.pbix` report inside the `Power bi/` folder and connect it to the `marts` schema in PostgreSQL.

---

## Project Documentation

* [Presentation (HTML)](docs/Smart_Shipping_DEPI_Presentation.html)
* [Final Project Documentation (PDF)](docs/Smart_Shipping_Final_Project_Documentation.pdf)
* [One-Slide Infographic (PDF)](docs/Smart_Shipping_One_Slide_Infographic.pdf)

---

## Team

| Member | Role | GitHub |
| :--- | :--- | :--- |
| **Ziad Sameh Behairy** | Team Leader, Ingestion & ETL | [@ZiadSamehBehairy](https://github.com/ZiadSamehBehairy) |
| **Abdelrahman Ahmed** | Airflow, Docker & Pipeline Integration | [@3bdelrhman8](https://github.com/3bdelrhman8) |
| **Abdallah Gaber** | Database & Data Quality | [@abdalla122344](https://github.com/abdalla122344) |
| **Omar Mostafa** | dbt & Data Modeling | [@omarmos988](https://github.com/omarmos988) |
| **Mahmoud Ali** | Analytics & KPIs | [@Mahmoudali107](https://github.com/Mahmoudali107) |

---

## License

This project is licensed under the [MIT License](LICENSE).
