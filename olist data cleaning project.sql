

-- OLIST CUSTOMERS DATA CLEANING PROJECT



-- STEP 1: CREATE A STAGING TABLE
-- Preserve the original raw dataset.

CREATE TABLE olist_customers_cleaning
LIKE olist_customers_dataset;

INSERT INTO olist_customers_cleaning
SELECT *
FROM olist_customers_dataset;


-- STEP 2: CHECK FOR DUPLICATES
-- Assign row numbers to customer IDs.
-- Duplicate records will have row_num greater than 1.

SELECT *
FROM (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY customer_id
        ) AS row_num
    FROM olist_customers_cleaning
) AS duplicate_check
WHERE row_num > 1;


-- STEP 2: REMOVE DUPLICATES

create table  olist_customers_cleaning2 as
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY customer_id
        ) AS row_num
    FROM olist_customers_cleaning;

select*
from olist_customers_cleaning2 
WHERE row_num > 1;

-- we wnt to drop the row_num column

alter table olist_customers_cleaning2
drop column row_num;


-- STEP 3: CHECK FOR NULL VALUES

SELECT
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(customer_unique_id IS NULL) AS missing_unique_id,
    SUM(customer_zip_code_prefix IS NULL) AS missing_zip,
    SUM(customer_city IS NULL) AS missing_city,
    SUM(customer_state IS NULL) AS missing_state
FROM olist_customers_cleaning2;


-- STEP 4: REMOVE NULL AND BLANK VALUES

DELETE FROM olist_customers_cleaning2
WHERE
    customer_id IS NULL
    OR TRIM(customer_id) = ''
    OR customer_unique_id IS NULL
    OR TRIM(customer_unique_id) = ''
    OR customer_zip_code_prefix IS NULL
    OR customer_city IS NULL
    OR TRIM(customer_city) = ''
    OR customer_state IS NULL
    OR TRIM(customer_state) = '';


-- STEP 5: STANDARDIZE CUSTOMER CITY AND STATE
select*
from olist_customers_cleaning2;

UPDATE olist_customers_cleaning2
SET
    customer_city = upper(TRIM(customer_city)),
    customer_state = UPPER(TRIM(customer_state));
    
-- STEP 6: STANDARDIZE ZIP CODE PREFIX

ALTER TABLE olist_customers_cleaning2
MODIFY customer_zip_code_prefix VARCHAR(5);

UPDATE olist_customers_cleaning2
SET customer_zip_code_prefix =
    LPAD(TRIM(customer_zip_code_prefix), 5, '0');




-- STEP 7: FINAL DATA VALIDATION

-- Check total cleaned records.

SELECT COUNT(*) AS total_cleaned_records
FROM olist_customers_cleaning2;



-- Check for remaining duplicate customer IDs.

SELECT
    customer_id,
    COUNT( customer_id) AS duplicate_count
FROM olist_customers_cleaning2
GROUP BY customer_id
HAVING COUNT(*) >1 ;

-- Check for remaining missing values.

SELECT *
FROM olist_customers_cleaning2
WHERE
    customer_id IS NULL
    OR customer_unique_id IS NULL
    OR customer_zip_code_prefix IS NULL
    OR customer_city IS NULL
    OR customer_state IS NULL;


-- STEP 8: PREVIEW FINAL CLEANED DATA

SELECT *
FROM olist_customers_cleaning2;
