# Unequal Inflation: Analyzing and Predicting Cost-of-Living Pressures Across Income Groups

**Course:** CS 210 – Data Management in Data Science  
**Author:** Priyanka Morampudi

## Project Overview

This project analyzes estimated household basket cost increases across lower-, middle-, and higher-income groups from January 2020 through September 2026. It combines CPI and household expenditure data and compares linear regression with a persistence baseline for predicting monthly inflation using Mean Absolute Error (MAE).

## Software Requirements

- Python 3
- PostgreSQL
- Visual Studio Code with Python and Jupyter extensions

PostgreSQL download: https://www.postgresql.org/download/

## Download the Project

Download the repository as a ZIP file, extract it, and open the project folder in VS Code. All required datasets are included in the repository.

## Python Environment Setup

Create a virtual environment:

```bash
python3 -m venv .venv
```

Activate the environment:

**macOS/Linux:**

```bash
source .venv/bin/activate
```

**Windows PowerShell:**

```powershell
.venv\Scripts\Activate.ps1
```

On Windows, use `python` instead of `python3` if necessary.

Install the required libraries:

```bash
python -m pip install pandas numpy matplotlib scikit-learn "psycopg[binary]" jupyter ipykernel
```

Select `.venv` as the Python kernel in VS Code.

## PostgreSQL Setup

Connect to PostgreSQL:

```bash
psql -h localhost -p 5432 -U postgres -d postgres
```

Create the database:

```sql
CREATE DATABASE unequal_inflation_bls;
```

Exit PostgreSQL:

```
\q
```

**Database connection settings:**

- Host: localhost
- Port: 5432
- Database: unequal_inflation_bls
- Username: postgres
- Password: Your PostgreSQL password

If your username or port differs, update the terminal commands and connection settings in `data_integration.ipynb`, `sql_validation.ipynb`, and `predictive_modeling.ipynb`.

Enter your own PostgreSQL password when asked. Passwords are not hardcoded.

If `psql` is not recognized, add the PostgreSQL `bin` directory to your system PATH or use its full executable path.

For example, the macOS installation path used for this project was:

```
/Library/PostgreSQL/19/bin/psql
```

## Project Execution

Run all commands from the main project directory. Execute all notebook cells in the following order using the `.venv` kernel.

### Phase 1 – Data Cleaning

Run `data_cleaning.ipynb`.

Generates four cleaned CSV files in `data/cleaned_data/`.

### Phase 2 – Exploratory Data Analysis

Run `exploratory_analysis.ipynb`.

Generates economic analysis results and eight visualizations.

### Phase 3 – PostgreSQL Database Design

Run the following terminal command:

```bash
psql -h localhost -p 5432 -U postgres -d unequal_inflation_bls -v ON_ERROR_STOP=1 --single-transaction -f sql/schema.sql
```

Creates six relational tables. Execute this file only once for a newly created database.

### Phase 4 – Data Integration

Run `data_integration.ipynb`.

Enter your PostgreSQL password when prompted. The notebook loads and validates 2,084 database records.

### Phase 5 – SQL-Based Economic Analysis

Run the following terminal command:

```bash
psql -h localhost -p 5432 -U postgres -d unequal_inflation_bls -v ON_ERROR_STOP=1 --single-transaction -f sql/economic_analysis.sql
```

Creates ten SQL views.

Next, run `sql_validation.ipynb` and enter your PostgreSQL password. All ten validation checks should pass.

### Phase 6 – Predictive Modeling

Run `predictive_modeling.ipynb`.

Enter your PostgreSQL password when prompted. The notebook generates baseline and linear regression predictions.

### Phase 7 – Model Evaluation

Run `model_evaluation.ipynb`.

Evaluates forecasting performance using MAE.

### Phase 8 – Final Visualizations

Run `final_visualizations.ipynb`.

Generates four forecasting visualizations.

All cleaned datasets, analytical results, and visualizations are saved in `data/cleaned_data/`, `results/`, and `figures/`, respectively.

## Data Sources and Attribution

All input datasets were obtained directly from publicly available U.S. Bureau of Labor Statistics (BLS) statistics. The project uses monthly CPI-U data and annual Consumer Expenditure Survey (CE) data for the lowest, third, and highest income quintiles.

The original TXT data were converted into CSV files using a CSV converter.

**Data Sources:**

- BLS Series Report: https://data.bls.gov/cgi-bin/srgate
- Consumer Price Index: https://www.bls.gov/cpi/
- Consumer Expenditure Surveys: https://www.bls.gov/cex/

**Original data source: U.S. Bureau of Labor Statistics (BLS).**

## Learning Resources
- [EnterpriseDB (EDB) – PostgreSQL Download](https://www.enterprisedb.com/downloads/postgres-postgresql-downloads)
- [YouTube Tutorial 1](https://www.youtube.com/watch?v=l1X9_4NsnyI)
- [YouTube Tutorial 2](https://www.youtube.com/watch?v=bOb0w70CAZw)
- [W3Schools – Python Linear Regression](https://www.w3schools.com/python/python_ml_linear_regression.asp)
- [W3Schools – PostgreSQL CREATE TABLE](https://www.w3schools.com/postgresql/postgresql_create_table.php)
- [W3Schools – SQL Tutorial](https://www.w3schools.com/sql/)
- [W3Schools – Python Tutorial](https://www.w3schools.com/python/)

These resources were used to understand PostgreSQL setup, database management, Python, SQL, and linear regression.
