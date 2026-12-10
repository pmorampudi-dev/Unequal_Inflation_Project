# Unequal Inflation: Analyzing and Predicting Cost-of-Living Pressures Across Income Groups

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
All original datasets were obtained from the U.S. Bureau of Labor Statistics (BLS) through the [BLS Series Report Tool](https://data.bls.gov/cgi-bin/srgate). The CSV files used in this project are included in this repository.  The original data can also be accessed through the BLS Series Report Tool using the series IDs listed below.

### Consumer Price Index (CPI-U)
- **Period:** January 2010 – September 2026
- **Frequency:** Monthly
- **Geographic coverage:** U.S. city average
- **Seasonal adjustment:** Not seasonally adjusted

| Category | BLS Series ID |
|---|---|
| Food | `CUUR0000SAF1` |
| Housing | `CUUR0000SAH` |
| Transportation | `CUUR0000SAT` |
| Medical Care | `CUUR0000SAM` |
| Apparel | `CUUR0000SAA` |
| Recreation | `CUUR0000SAR` |

Source: [BLS Consumer Price Index](https://www.bls.gov/cpi/)

### Consumer Expenditure Survey (CE)
- **Period:** 1984–2024
- **Frequency:** Annual
- **Income groups:** Lowest, third, and highest income quintiles, representing lower-, middle-, and higher-income households, respectively.

| Category | Lower Income | Middle Income | Higher Income |
|---|---|---|---|
| Food | `CXUFOODTOTLLB0102M` | `CXUFOODTOTLLB0104M` | `CXUFOODTOTLLB0106M` |
| Housing | `CXUHOUSINGLB0102M` | `CXUHOUSINGLB0104M` | `CXUHOUSINGLB0106M` |
| Transportation | `CXUTRANSLB0102M` | `CXUTRANSLB0104M` | `CXUTRANSLB0106M` |
| Healthcare | `CXUHEALTHLB0102M` | `CXUHEALTHLB0104M` | `CXUHEALTHLB0106M` |
| Apparel | `CXUAPPARELLB0102M` | `CXUAPPARELLB0104M` | `CXUAPPARELLB0106M` |
| Entertainment | `CXUENTRTAINLB0102M` | `CXUENTRTAINLB0104M` | `CXUENTRTAINLB0106M` |
| Total Expenditure | `CXUTOTALEXPLB0102M` | `CXUTOTALEXPLB0104M` | `CXUTOTALEXPLB0106M` |

Source: [BLS Consumer Expenditure Surveys](https://www.bls.gov/cex/)

### Data Access and Reproducibility
The original data was downloaded from the U.S. Bureau of Labor Statistics (BLS) in TXT format and converted into CSV files. All CSV files containing original BLS data begin with bls_ in their filenames. All other CSV files in this repository were created as part of the project's data cleaning, analysis, and modeling processes. These files are not official BLS datasets and do not represent BLS findings.

All datasets contain publicly available, aggregated economic data or data derived from it and do not contain personally identifiable information. All data cleaning, transformations, analyses, predictive models, results, and visualizations were independently completed by the author and do not represent official BLS findings, publications, or endorsements.

**Original data source: U.S. Bureau of Labor Statistics (BLS).**
