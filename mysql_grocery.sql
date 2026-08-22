SELECT COUNT(*) AS rows_imported
FROM grocery_transactions_mysql;
ALTER TABLE grocery_transactions_mysql DISABLE KEYS;

LOAD DATA LOCAL INFILE 'D:/data analysis/We Analyzed Grocery Store Data with 4 Different Tools  Excel vs Power BI vs SQL vs Python/files/grocery_transactions_mysql.csv'
INTO TABLE grocery_transactions_mysql
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    transaction_id,
    purchase_datetime,
    purchase_date,
    purchase_hour,
    cashier_id,
    line_seq,
    barcode,
    product_name,
    quantity,
    unit_price,
    revenue
);

SELECT COUNT(*) AS total_rows
FROM grocery_transactions_mysql;
ALTER TABLE grocery_transactions_mysql enable keys ;
SHOW TABLE STATUS;

SELECT * from grocery_transactions_mysql limit 10;

-- 1. Top products by revenue share
SELECT product_name,
       SUM(revenue) AS total_revenue,
       ROUND(100.0 * SUM(revenue) / (SELECT SUM(revenue) FROM grocery_transactions_mysql), 2) AS pct_of_total
FROM grocery_transactions_mysql
GROUP BY product_name
ORDER BY total_revenue DESC
LIMIT 5;

-- 2. Average basket value by month
SELECT
       MONTH(purchase_datetime) AS month_number,
       DATE_FORMAT(purchase_datetime, '%M') AS month,
       ROUND( SUM(revenue) / COUNT(DISTINCT transaction_id), 2) AS avg_basket_value
FROM grocery_transactions_mysql
GROUP BY    MONTH(purchase_datetime),  DATE_FORMAT(purchase_datetime, '%M')
ORDER BY avg_basket_value DESC; 

-- 3. Peak revenue hours
SELECT purchase_hour, SUM(revenue) AS total_revenue
FROM grocery_transactions_mysql GROUP BY purchase_hour ORDER BY total_revenue DESC LIMIT 5;

-- 4. Cashier comparison
SELECT cashier_id, COUNT(DISTINCT transaction_id) AS num_transactions,
       SUM(revenue) AS total_revenue,
       ROUND(SUM(revenue)*1.0/COUNT(DISTINCT transaction_id), 2) AS avg_basket_value
FROM grocery_transactions_mysql GROUP BY cashier_id;

-- 5. Market basket — what's bought with Lait
SELECT 
    t2.product_name AS also_bought_with_lait,
    COUNT(*) AS times_together
FROM grocery_transactions_mysql t1
JOIN grocery_transactions_mysql t2
    ON t1.transaction_id = t2.transaction_id
    AND t1.product_name <> t2.product_name
WHERE t1.product_name = 'Lait'
GROUP BY t2.product_name
ORDER BY times_together DESC
LIMIT 5;

-- 6. Average basket size by month
SELECT  DATE_FORMAT(purchase_datetime, '%m') AS month,
    ROUND( SUM(quantity) / COUNT(DISTINCT transaction_id), 2) AS avg_items_per_basket
FROM grocery_transactions_mysql
GROUP BY DATE_FORMAT(purchase_datetime, '%m')
ORDER BY avg_items_per_basket DESC;

-- 7. Revenue by day of week
SELECT
    DAYOFWEEK(purchase_datetime) AS day_number,
    DAYNAME(purchase_datetime) AS day_of_week,
    ROUND(SUM(revenue), 2) AS total_revenue,
    COUNT(DISTINCT transaction_id) AS num_transactions,
    ROUND(
        SUM(revenue) / COUNT(DISTINCT transaction_id),
        2
    ) AS avg_basket_value
FROM grocery_transactions_mysql
WHERE purchase_datetime IS NOT NULL
GROUP BY
    DAYOFWEEK(purchase_datetime),
    DAYNAME(purchase_datetime)
ORDER BY total_revenue DESC;

-- 8. Quantity distribution (sample: Lait, Bananes, Café moulu, Fromages)
SELECT product_name, quantity, COUNT(*) AS num_lines
FROM grocery_transactions_mysql
WHERE product_name IN ('Lait','Bananes','Café moulu','Fromages')
GROUP BY product_name, quantity ORDER BY product_name, quantity;

-- 9. Price vs. quantity purchased (highest-priced products)
SELECT product_name, unit_price, ROUND(AVG(quantity), 2) AS avg_qty_per_line
FROM grocery_transactions_mysql GROUP BY product_name, unit_price ORDER BY unit_price DESC LIMIT 10;

-- 10. Revenue per appearance (efficiency ranking)
SELECT product_name, COUNT(*) AS num_appearances, SUM(revenue) AS total_revenue,
       ROUND(SUM(revenue)*1.0/COUNT(*), 2) AS revenue_per_appearance
FROM grocery_transactions_mysql GROUP BY product_name ORDER BY revenue_per_appearance DESC LIMIT 5;



