-- Phase 3: PostgreSQL Database Design
-- Create a relational database structure to store and connect the cleaned BLS datasets.

-- Store the three income groups
CREATE TABLE income_groups (
    income_group_id SERIAL PRIMARY KEY,
    group_name VARCHAR(20) NOT NULL UNIQUE,
    CHECK (group_name IN ('lower', 'middle', 'higher'))
);

-- Store the CPI and expenditure category names
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE
);

-- Store monthly CPI values for each category
CREATE TABLE monthly_prices (
    category_id INTEGER NOT NULL,
    date DATE NOT NULL,
    price_index NUMERIC(12, 4),

    PRIMARY KEY (category_id, date),

    FOREIGN KEY (category_id)
        REFERENCES categories(category_id),

    CHECK (price_index > 0),
    CHECK (EXTRACT(DAY FROM date) = 1)
);

-- Store annual spending by income group and category
CREATE TABLE annual_spending (
    income_group_id INTEGER NOT NULL,
    category_id INTEGER NOT NULL,
    year INTEGER NOT NULL,
    annual_expenditure NUMERIC(12, 2) NOT NULL,

    PRIMARY KEY (income_group_id, category_id, year),

    FOREIGN KEY (income_group_id)
        REFERENCES income_groups(income_group_id),

    FOREIGN KEY (category_id)
        REFERENCES categories(category_id),

    CHECK (year BETWEEN 1984 AND 2024),
    CHECK (annual_expenditure > 0)
);

-- Connect expenditure categories with CPI categories
CREATE TABLE category_mappings (
    spending_category_id INTEGER PRIMARY KEY,
    price_category_id INTEGER NOT NULL UNIQUE,
    mapping_notes TEXT NOT NULL,

    FOREIGN KEY (spending_category_id)
        REFERENCES categories(category_id),

    FOREIGN KEY (price_category_id)
        REFERENCES categories(category_id)
);

-- Store total annual spending for each income group
CREATE TABLE total_expenditure (
    income_group_id INTEGER NOT NULL,
    year INTEGER NOT NULL,
    total_expenditure NUMERIC(12, 2) NOT NULL,

    PRIMARY KEY (income_group_id, year),

    FOREIGN KEY (income_group_id)
        REFERENCES income_groups(income_group_id),

    CHECK (year BETWEEN 1984 AND 2024),
    CHECK (total_expenditure > 0)
);

-- Create indexes to support filtering by date, category, and year
CREATE INDEX idx_monthly_prices_date
ON monthly_prices(date);

CREATE INDEX idx_annual_spending_category_year
ON annual_spending(category_id, year);

CREATE INDEX idx_total_expenditure_year
ON total_expenditure(year);