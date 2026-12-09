-- Phase 5: SQL-Based Economic Analysis
-- Analyze household spending, inflation, and basket costs using PostgreSQL.

-- Calculate fixed spending weights for each income group
CREATE OR REPLACE VIEW spending_weights_2019 AS
SELECT
    i.group_name AS income_group,
    c.category_name AS category,
    s.annual_expenditure,
    SUM(s.annual_expenditure) OVER (
        PARTITION BY i.group_name
    ) AS selected_expenditure,
    s.annual_expenditure / SUM(s.annual_expenditure) OVER (
        PARTITION BY i.group_name
    ) AS spending_weight
FROM annual_spending s
JOIN income_groups i
    ON s.income_group_id = i.income_group_id
JOIN categories c
    ON s.category_id = c.category_id
WHERE s.year = 2019;

-- Calculate the share of total expenditure covered by the selected categories
CREATE OR REPLACE VIEW expenditure_coverage_2019 AS
SELECT
    i.group_name AS income_group,
    SUM(s.annual_expenditure) AS selected_expenditure,
    t.total_expenditure,
    SUM(s.annual_expenditure)
        / t.total_expenditure * 100 AS coverage_percent,
    100 - SUM(s.annual_expenditure)
        / t.total_expenditure * 100 AS excluded_percent
FROM annual_spending s
JOIN income_groups i
    ON s.income_group_id = i.income_group_id
JOIN total_expenditure t
    ON s.income_group_id = t.income_group_id
    AND s.year = t.year
WHERE s.year = 2019
GROUP BY i.group_name, t.total_expenditure;

-- Match expenditure weights with their corresponding CPI categories
CREATE OR REPLACE VIEW mapped_spending_weights AS
SELECT
    w.income_group,
    w.category AS spending_category,
    p.category_name AS price_category,
    w.spending_weight
FROM spending_weights_2019 w
JOIN categories s
    ON w.category = s.category_name
JOIN category_mappings m
    ON s.category_id = m.spending_category_id
JOIN categories p
    ON m.price_category_id = p.category_id;

-- Rebase each CPI category to January 2020
CREATE OR REPLACE VIEW rebased_price_indexes AS
WITH base_prices AS (
    SELECT category_id, price_index AS base_price
    FROM monthly_prices
    WHERE date = '2020-01-01'
)
SELECT
    p.date,
    c.category_name AS category,
    p.price_index,
    b.base_price,
    p.price_index / b.base_price * 100 AS rebased_index
FROM monthly_prices p
JOIN categories c
    ON p.category_id = c.category_id
JOIN base_prices b
    ON p.category_id = b.category_id
WHERE p.date BETWEEN '2020-01-01' AND '2026-09-01';

-- Calculate month-over-month inflation for each CPI category
CREATE OR REPLACE VIEW monthly_category_inflation AS
WITH previous_prices AS (
    SELECT
        p.date,
        c.category_name AS category,
        p.price_index,
        LAG(p.price_index, 1) OVER (
            PARTITION BY p.category_id
            ORDER BY p.date
        ) AS previous_price
    FROM monthly_prices p
    JOIN categories c
        ON p.category_id = c.category_id
)
SELECT
    date,
    category,
    price_index,
    (price_index / NULLIF(previous_price, 0) - 1)
        * 100 AS monthly_inflation
FROM previous_prices;

-- Calculate year-over-year inflation for each CPI category
CREATE OR REPLACE VIEW annual_category_inflation AS
WITH previous_prices AS (
    SELECT
        p.date,
        c.category_name AS category,
        p.price_index,
        LAG(p.price_index, 12) OVER (
            PARTITION BY p.category_id
            ORDER BY p.date
        ) AS previous_year_price
    FROM monthly_prices p
    JOIN categories c
        ON p.category_id = c.category_id
)
SELECT
    date,
    category,
    price_index,
    (price_index / NULLIF(previous_year_price, 0) - 1)
        * 100 AS annual_inflation
FROM previous_prices;

-- Calculate weighted household basket cost indexes
CREATE OR REPLACE VIEW household_basket_indexes AS
SELECT
    w.income_group,
    p.date,
    CASE
        WHEN COUNT(p.rebased_index) = 6
        THEN SUM(p.rebased_index * w.spending_weight)
        ELSE NULL
    END AS basket_index
FROM rebased_price_indexes p
JOIN mapped_spending_weights w
    ON p.category = w.price_category
GROUP BY w.income_group, p.date;

-- Calculate cumulative household cost increases through September 2026
CREATE OR REPLACE VIEW household_cost_increases AS
SELECT
    income_group,
    basket_index,
    basket_index - 100 AS cumulative_increase
FROM household_basket_indexes
WHERE date = '2026-09-01';

-- Calculate monthly and annual household basket inflation
CREATE OR REPLACE VIEW household_basket_inflation AS
WITH previous_indexes AS (
    SELECT
        income_group,
        date,
        basket_index,
        LAG(basket_index, 1) OVER (
            PARTITION BY income_group
            ORDER BY date
        ) AS previous_month,
        LAG(basket_index, 12) OVER (
            PARTITION BY income_group
            ORDER BY date
        ) AS previous_year
    FROM household_basket_indexes
)
SELECT
    income_group,
    date,
    basket_index,
    (basket_index / NULLIF(previous_month, 0) - 1)
        * 100 AS monthly_inflation,
    (basket_index / NULLIF(previous_year, 0) - 1)
        * 100 AS annual_inflation
FROM previous_indexes;

-- Calculate each category's contribution to household cost increases
CREATE OR REPLACE VIEW category_contributions AS
SELECT
    w.income_group,
    w.spending_category,
    (p.rebased_index - 100)
        * w.spending_weight AS contribution
FROM rebased_price_indexes p
JOIN mapped_spending_weights w
    ON p.category = w.price_category
WHERE p.date = '2026-09-01';