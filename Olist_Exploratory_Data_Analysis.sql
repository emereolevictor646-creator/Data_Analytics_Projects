
-- ===============================================================
-- Exploratory in sql using olist customers clean
-- Dataset: Olist Brazilian E-Commerce Customers
-- ============================================================



-- pt1. EXPLORE THE DATA


-- STEP 1: View all records in the cleaned table

SELECT *
FROM olist_customers_cleaning2;


-- STEP 2: Select only the columns we need

SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM olist_customers_cleaning2;


-- STEP 3: Check the total number of customer records

SELECT COUNT(*) AS total_customer_records
FROM olist_customers_cleaning2;


-- STEP 4: Check the number of unique customers

SELECT COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM olist_customers_cleaning2;


-- STEP 5: Check the number of unique customer cities

SELECT COUNT(DISTINCT customer_city) AS total_cities
FROM olist_customers_cleaning2;


-- STEP 6: Check the number of unique states

SELECT COUNT(DISTINCT customer_state) AS total_states
FROM olist_customers_cleaning2;



-- 2. EASY EXPLORATORY QUERIES


-- STEP 7: Find the most common customer city

SELECT
    customer_city,
    COUNT( customer_city) AS total_customers
FROM olist_customers_cleaning2
GROUP BY customer_city
ORDER BY total_customers DESC
LIMIT 10;


-- STEP 8: Find the state with the highest number of customers

SELECT
    customer_state,
    COUNT(distinct customer_unique_id) AS total_customers
FROM olist_customers_cleaning2
GROUP BY customer_state
ORDER BY total_customers DESC
LIMIT 10;









































































-- STEP 9: Find the state with the lowest number of customers

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM olist_customers_clean
GROUP BY customer_state
ORDER BY total_customers ASC
LIMIT 10;


-- STEP 10: Find the highest and lowest customer ZIP prefixes

SELECT
    MAX(customer_zip_code_prefix) AS highest_zip_prefix,
    MIN(customer_zip_code_prefix) AS lowest_zip_prefix
FROM olist_customers_clean;


-- STEP 11: Find how many customer records belong to each state

SELECT
    customer_state,
    COUNT(*) AS total_records
FROM olist_customers_clean
GROUP BY customer_state
ORDER BY total_records DESC;


-- ============================================================
-- 3. INTERMEDIATE EXPLORATORY QUERIES
-- ============================================================

-- STEP 12: Find the top 10 cities with the most unique customers

SELECT
    customer_city,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM olist_customers_clean
GROUP BY customer_city
ORDER BY unique_customers DESC
LIMIT 10;


-- STEP 13: Find cities with more than 100 customer records

SELECT
    customer_city,
    COUNT(*) AS total_customers
FROM olist_customers_clean
GROUP BY customer_city
HAVING COUNT(*) > 100
ORDER BY total_customers DESC;


-- STEP 14: Find how many different cities exist in each state

SELECT
    customer_state,
    COUNT(DISTINCT customer_city) AS total_cities
FROM olist_customers_clean
GROUP BY customer_state
ORDER BY total_cities DESC;


-- STEP 15: Find ZIP prefixes with the most customer records

SELECT
    customer_zip_code_prefix,
    COUNT(*) AS total_customers
FROM olist_customers_clean
GROUP BY customer_zip_code_prefix
ORDER BY total_customers DESC
LIMIT 10;


-- STEP 16: Find the number of unique customers in each state

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM olist_customers_clean
GROUP BY customer_state
ORDER BY unique_customers DESC;


-- STEP 17: Compare customer records against unique customers

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM olist_customers_clean;


-- ============================================================
-- 4. ADVANCED EXPLORATORY QUERIES
-- ============================================================

-- STEP 18: Rank states according to their number of customers

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS total_customers,
    DENSE_RANK() OVER (
        ORDER BY COUNT(DISTINCT customer_unique_id) DESC
    ) AS state_rank
FROM olist_customers_clean
GROUP BY customer_state;


-- STEP 19: Find the top 3 cities in each state

WITH City_Rank AS
(
    SELECT
        customer_state,
        customer_city,
        COUNT(DISTINCT customer_unique_id) AS total_customers,
        DENSE_RANK() OVER (
            PARTITION BY customer_state
            ORDER BY COUNT(DISTINCT customer_unique_id) DESC
        ) AS city_rank
    FROM olist_customers_clean
    GROUP BY customer_state, customer_city
)

SELECT *
FROM City_Rank
WHERE city_rank <= 3
ORDER BY customer_state, city_rank;


-- STEP 20: Calculate each state's percentage of total customers

WITH State_Customers AS
(
    SELECT
        customer_state,
        COUNT(DISTINCT customer_unique_id) AS total_customers
    FROM olist_customers_clean
    GROUP BY customer_state
)

SELECT
    customer_state,
    total_customers,
    ROUND(
        total_customers * 100.0 /
        SUM(total_customers) OVER (), 2
    ) AS customer_percentage
FROM State_Customers
ORDER BY customer_percentage DESC;


-- ============================================================
-- 5. FINAL DATA SUMMARY
-- ============================================================

-- STEP 21: Create a summary of the cleaned customer dataset

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(DISTINCT customer_city) AS total_cities,
    COUNT(DISTINCT customer_state) AS total_states,
    COUNT(DISTINCT customer_zip_code_prefix) AS total_zip_prefixes
FROM olist_customers_clean;


-- STEP 22: Preview the final dataset

SELECT *
FROM olist_customers_clean;
