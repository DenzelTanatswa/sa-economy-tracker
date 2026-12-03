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