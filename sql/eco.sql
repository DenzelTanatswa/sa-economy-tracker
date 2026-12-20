select current_database();
create table if not exists cpi_headline_monthly (
series_code Varchar(20) NOT NULL,
month_code VARCHAR(12) NOT NULL,
cpi_index NUMERIC(12,4),
date DATE NOT NULL,
cpi_yoy_pct NUMERIC(12,4),
cpi_mom_pct NUMERIC(12,4),
PRIMARY KEY (series_code,date)
);

create table if not exists cpi_categories_monthly (
series_code Varchar(20) NOT NULL,
category VARCHAR(150) NOT NULL,
cpi_index NUMERIC(12,4),
date DATE NOT NULL,
cpi_yoy_pct NUMERIC(12,4),
cpi_mom_pct NUMERIC(12,4),
PRIMARY KEY (series_code,date)
);

create table if not exists cpi_provinces_monthly (
series_code Varchar(20) NOT NULL,
province VARCHAR(100) NOT NULL,
cpi_index NUMERIC(12,4),
date DATE NOT NULL,
cpi_yoy_pct NUMERIC(12,4),
cpi_mom_pct NUMERIC(12,4),
PRIMARY KEY (series_code,date)
);

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_name IN (
    'cpi_headline_monthly',
    'cpi_categories_monthly',
    'cpi_provinces_monthly'
)
ORDER BY table_name;

SELECT
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
AND table_name LIKE 'cpi_%'
ORDER BY table_name, ordinal_position;

SELECT
    'cpi_headline_monthly' AS table_name,
    COUNT(*) AS total_records
FROM cpi_headline_monthly

UNION ALL

SELECT
    'cpi_categories_monthly',
    COUNT(*)
FROM cpi_categories_monthly

UNION ALL

SELECT
    'cpi_provinces_monthly',
    COUNT(*)
FROM cpi_provinces_monthly;

SELECT
min(date) as earliest_month,
max(date) as latest_month,
count (*) as total_records 
from cpi_headline_monthly;

SELECT
    date,
    cpi_index,
    cpi_yoy_pct,
    cpi_mom_pct
FROM cpi_headline_monthly
ORDER BY date DESC
LIMIT 5;

-- Category coverage
SELECT
    COUNT(DISTINCT category) AS categories,
    COUNT(*) AS total_records
FROM cpi_categories_monthly;

-- Provincial coverage
SELECT
    COUNT(DISTINCT province) AS provinces,
    COUNT(*) AS total_records
FROM cpi_provinces_monthly;

SELECT 
category,
COUNT(*) AS total_records, 
MIN(date) AS earliest_months,
MAX(date) AS latest_month
FROM cpi_categories_monthly
GROUP BY category 
ORDER BY category;

SELECT
    category,
    COUNT(*) AS total_rows,
    COUNT(cpi_index) AS available_index_values,
    COUNT(*) - COUNT(cpi_index) AS missing_index_values,
    MIN(date) FILTER (WHERE cpi_index IS NOT NULL) AS first_available_month,
    MAX(date) FILTER (WHERE cpi_index IS NOT NULL) AS latest_available_month
FROM cpi_categories_monthly
WHERE category = 'Insurance and financial services'
GROUP BY category;

SELECT
    date,
    cpi_index,
    cpi_yoy_pct,
    cpi_mom_pct
FROM cpi_headline_monthly
ORDER BY date;

SELECT
    ROUND(AVG(cpi_yoy_pct), 2) AS average_yoy_inflation,
    ROUND(MAX(cpi_yoy_pct), 2) AS highest_yoy_inflation,
    ROUND(MIN(cpi_yoy_pct), 2) AS lowest_yoy_inflation,
    COUNT(*) AS monthly_observations
FROM cpi_headline_monthly
WHERE cpi_yoy_pct IS NOT NULL;

SELECT
    date,
    cpi_yoy_pct,
    CASE
        WHEN cpi_yoy_pct = (
            SELECT MAX(cpi_yoy_pct)
            FROM cpi_headline_monthly
        ) THEN 'Highest inflation'
        WHEN cpi_yoy_pct = (
            SELECT MIN(cpi_yoy_pct)
            FROM cpi_headline_monthly
        ) THEN 'Lowest inflation'
    END AS inflation_event
FROM cpi_headline_monthly
WHERE cpi_yoy_pct = (
    SELECT MAX(cpi_yoy_pct)
    FROM cpi_headline_monthly
)
OR cpi_yoy_pct = (
    SELECT MIN(cpi_yoy_pct)
    FROM cpi_headline_monthly
)
ORDER BY date;

CREATE OR REPLACE VIEW vw_national_cpi_trend AS
SELECT
    date,
    cpi_index,
    cpi_yoy_pct,
    cpi_mom_pct
FROM cpi_headline_monthly
ORDER BY date;

SELECT *
FROM vw_national_cpi_trend
ORDER BY date DESC
LIMIT 12;

SELECT
    date,
    cpi_yoy_pct,
    CASE
        WHEN cpi_yoy_pct = (
            SELECT MAX(cpi_yoy_pct)
            FROM cpi_headline_monthly
        ) THEN 'Highest'
        WHEN cpi_yoy_pct = (
            SELECT MIN(cpi_yoy_pct)
            FROM cpi_headline_monthly
        ) THEN 'Lowest'
    END AS inflation_event
FROM cpi_headline_monthly
WHERE cpi_yoy_pct IS NOT NULL
ORDER BY cpi_yoy_pct;

SELECT
    category,
    date,
    cpi_index,
    cpi_yoy_pct,
    cpi_mom_pct
FROM cpi_categories_monthly
WHERE date = (
    SELECT MAX(date)
    FROM cpi_categories_monthly
    WHERE category = 'All Items'
)
AND category <> 'All Items'
AND cpi_yoy_pct IS NOT NULL
ORDER BY cpi_yoy_pct DESC;

CREATE OR REPLACE VIEW vw_category_inflation_latest AS
SELECT
    category,
    date,
    cpi_index,
    cpi_yoy_pct,
    cpi_mom_pct
FROM cpi_categories_monthly
WHERE date = (
    SELECT MAX(date)
    FROM cpi_categories_monthly
    WHERE category = 'All Items'
)
AND category <> 'All Items'
AND cpi_yoy_pct IS NOT NULL
ORDER BY cpi_yoy_pct DESC;

SELECT *
FROM vw_category_inflation_latest;


CREATE OR REPLACE VIEW vw_category_inflation_latest AS
SELECT
    category,
    date,
    cpi_index,
    cpi_yoy_pct,
    cpi_mom_pct
FROM cpi_categories_monthly
WHERE date = (
    SELECT MAX(date)
    FROM cpi_categories_monthly
    WHERE category = 'All Items'
)
AND category <> 'All Items'
AND cpi_yoy_pct IS NOT NULL;
SELECT *
FROM vw_category_inflation_latest
ORDER BY cpi_yoy_pct DESC;


SELECT
    province,
    date,
    cpi_index,
    cpi_yoy_pct,
    cpi_mom_pct
FROM cpi_provinces_monthly
WHERE date = (
    SELECT MAX(date)
    FROM cpi_provinces_monthly
)
ORDER BY cpi_yoy_pct DESC;

CREATE OR REPLACE VIEW vw_provincial_inflation_latest AS
SELECT
    province,
    date,
    cpi_index,
    cpi_yoy_pct,
    cpi_mom_pct
FROM cpi_provinces_monthly
WHERE date = (
    SELECT MAX(date)
    FROM cpi_provinces_monthly
);

SELECT *
FROM vw_provincial_inflation_latest
ORDER BY cpi_yoy_pct DESC;

CREATE OR REPLACE VIEW vw_gauteng_vs_national AS
SELECT
    g.date,
    g.cpi_index AS gauteng_cpi_index,
    g.cpi_yoy_pct AS gauteng_yoy_pct,
    g.cpi_mom_pct AS gauteng_mom_pct,
    n.cpi_index AS national_cpi_index,
    n.cpi_yoy_pct AS national_yoy_pct,
    n.cpi_mom_pct AS national_mom_pct,
    ROUND(
        (g.cpi_yoy_pct - n.cpi_yoy_pct)::numeric,
        2
    ) AS yoy_difference
FROM cpi_provinces_monthly g
INNER JOIN cpi_headline_monthly n
    ON g.date = n.date
WHERE g.province = 'Gauteng';

SELECT *
FROM vw_gauteng_vs_national
ORDER BY date DESC
LIMIT 12;

CREATE OR REPLACE VIEW vw_transport_inflation AS
SELECT
    date,
    cpi_index,
    cpi_yoy_pct,
    cpi_mom_pct
FROM cpi_categories_monthly
WHERE category = 'Transport';

SELECT *
FROM vw_transport_inflation
ORDER BY date DESC
LIMIT 12;

SELECT
    date,
    cpi_yoy_pct
FROM vw_transport_inflation
WHERE cpi_yoy_pct IS NOT NULL
ORDER BY cpi_yoy_pct DESC
LIMIT 1;

SELECT
    table_name
FROM information_schema.views
WHERE table_schema = 'public'
  AND table_name IN (
      'vw_national_cpi_trend',
      'vw_category_inflation_latest',
      'vw_provincial_inflation_latest',
      'vw_gauteng_vs_national',
      'vw_transport_inflation'
  )
ORDER BY table_name;