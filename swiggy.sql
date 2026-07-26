SELECT * FROM swiggy_data;

-- Data Validation & Cleaning
-- Null Check
SELECT
	SUM(CASE WHEN State IS NULL THEN 1 ELSE 0 END) AS null_state,
	SUM(CASE WHEN City IS NULL THEN 1 ELSE 0 END) AS null_city,
	SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS null_order_date,
	SUM(CASE WHEN Restaurant_Name IS NULL THEN 1 ELSE 0 END) AS null_restaurant,
	SUM(CASE WHEN Location IS NULL THEN 1 ELSE 0 END) AS null_location,
	SUM(CASE WHEN Category IS NULL THEN 1 ELSE 0 END) AS null_category,
	SUM(CASE WHEN Dish_Name IS NULL THEN 1 ELSE 0 END) AS null_dish,
	SUM(CASE WHEN Price_INR IS NULL THEN 1 ELSE 0 END) AS null_price,
	SUM(CASE WHEN Rating IS NULL THEN 1 ELSE 0 END) AS null_rating,
	SUM(CASE WHEN Rating_Count IS NULL THEN 1 ELSE 0 END) AS null_rating_count
FROM swiggy_data;

-- Blank or Empty Strings

DESCRIBE swiggy_data;

ALTER TABLE swiggy_data
CHANGE COLUMN `Order Date` Order_Date TEXT;

ALTER TABLE swiggy_data
CHANGE COLUMN `Restaurant Name` Restaurant_Name TEXT;

ALTER TABLE swiggy_data
CHANGE COLUMN `Dish Name` Dish_Name TEXT;

ALTER TABLE swiggy_data
CHANGE COLUMN `Price (INR)` Price_INR DOUBLE;

ALTER TABLE swiggy_data
CHANGE COLUMN `Rating Count` Rating_Count INT;

SELECT *
FROM swiggy_data
WHERE State = ''
   OR City = ''
   OR Restaurant_Name = ''
   OR Location = ''
   OR Category = ''
   OR Dish_Name = '';

-- Duplicate Detection

SELECT
        State,
        City,
        Order_Date,
        Restaurant_Name,
        Location,
        Category,
        Dish_Name,
        Price_INR,
        Rating,
        Rating_Count,
        COUNT(*) AS CNT
FROM swiggy_data
GROUP BY
        State,
        City,
        Order_Date,
        Restaurant_Name,
        Location,
        Category,
        Dish_Name,
        Price_INR,
        Rating,
        Rating_Count
HAVING COUNT(*) > 1;

SELECT COUNT(*) FROM swiggy_data;


SHOW VARIABLES LIKE 'max_execution_time';
SHOW VARIABLES LIKE 'wait_timeout';
SHOW VARIABLES LIKE 'net_read_timeout';
SHOW VARIABLES LIKE 'net_write_timeout';

SELECT COUNT(*) FROM swiggy_data;
SELECT * FROM swiggy_data LIMIT 10;

ALTER TABLE swiggy_data
DROP COLUMN id;

DESCRIBE swiggy_data;

-- =====================================
-- CREATING STAR SCHEMA (MySQL)
-- =====================================

-- Dimension: Date
CREATE TABLE dim_date (
    date_id INT AUTO_INCREMENT PRIMARY KEY,
    Full_Date DATE,
    Year INT,
    Month INT,
    Month_Name VARCHAR(20),
    Quarter INT,
    Day INT,
    Week INT
);

SELECT Full_Date, COUNT(*) AS cnt
FROM dim_date
GROUP BY Full_Date
HAVING COUNT(*) > 1;

SELECT COUNT(*) FROM dim_date;

SELECT COUNT(DISTINCT Full_Date) FROM dim_date;

TRUNCATE TABLE dim_date;

-- Dimension: Location
CREATE TABLE dim_location (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    State VARCHAR(100),
    City VARCHAR(100),
    Location VARCHAR(200)
);

-- Dimension: Restaurant
CREATE TABLE dim_restaurant (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    Restaurant_Name VARCHAR(200)
);

-- Dimension: Category
CREATE TABLE dim_category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    Category VARCHAR(200)
);

-- Dimension: Dish
CREATE TABLE dim_dish (
    dish_id INT AUTO_INCREMENT PRIMARY KEY,
    Dish_Name VARCHAR(200)
);

SELECT * FROM swiggy_data;

-- FACT TABLE

CREATE TABLE fact_swiggy_orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,

    date_id INT,

    Price_INR DECIMAL(10,2),
    Rating DECIMAL(4,2),
    Rating_Count INT,

    location_id INT,
    restaurant_id INT,
    category_id INT,
    dish_id INT,

    FOREIGN KEY (date_id) REFERENCES dim_date(date_id),
    FOREIGN KEY (location_id) REFERENCES dim_location(location_id),
    FOREIGN KEY (restaurant_id) REFERENCES dim_restaurant(restaurant_id),
    FOREIGN KEY (category_id) REFERENCES dim_category(category_id),
    FOREIGN KEY (dish_id) REFERENCES dim_dish(dish_id)
);

SELECT *
FROM swiggy_data
ORDER BY State;

-- INSERT DATA INTO dim_date

INSERT INTO dim_date
(Full_Date, Year, Month, Month_Name, Quarter, Day, Week)

SELECT DISTINCT
    Order_Date,
    YEAR(Order_Date),
    MONTH(Order_Date),
    MONTHNAME (Order_Date),
    QUARTER(Order_Date),
    DAY(Order_Date),
    WEEK(Order_Date)
FROM swiggy_data
WHERE Order_Date IS NOT NULL;

SELECT * FROM dim_date;

INSERT INTO dim_location (State, City, Location)

SELECT DISTINCT
    State,
    City,
    Location
FROM swiggy_data;

INSERT INTO dim_restaurant (Restaurant_Name)

SELECT DISTINCT
    Restaurant_Name
FROM swiggy_data;

INSERT INTO dim_category (Category)

SELECT DISTINCT
    Category
FROM swiggy_data;

INSERT INTO dim_dish (Dish_Name)

SELECT DISTINCT
    Dish_Name
FROM swiggy_data;

-- INSERT DATA INTO FACT TABLE

INSERT INTO fact_swiggy_orders
(
    date_id,
    Price_INR,
    Rating,
    Rating_Count,
    location_id,
    restaurant_id,
    category_id,
    dish_id
)

SELECT
    dd.date_id,
    s.Price_INR,
    s.Rating,
    s.Rating_Count,
    dl.location_id,
    dr.restaurant_id,
    dc.category_id,
    dsh.dish_id

FROM swiggy_data s

JOIN dim_date dd
ON dd.Full_Date = s.Order_Date

JOIN dim_location dl
ON dl.State = s.State
AND dl.City = s.City
AND dl.Location = s.Location

JOIN dim_restaurant dr
ON dr.Restaurant_Name = s.Restaurant_Name

JOIN dim_category dc
ON dc.Category = s.Category

JOIN dim_dish dsh
ON dsh.Dish_Name = s.Dish_Name;


SELECT COUNT(*) FROM fact_swiggy_orders;

SELECT *
FROM fact_swiggy_orders f
JOIN dim_date d
    ON f.date_id = d.date_id
JOIN dim_location l
    ON f.location_id = l.location_id
JOIN dim_restaurant r
    ON f.restaurant_id = r.restaurant_id
JOIN dim_category c
    ON f.category_id = c.category_id
JOIN dim_dish di
    ON f.dish_id = di.dish_id;
    
-- How to verify the actual number of rows

SELECT COUNT(*)
FROM fact_swiggy_orders f
JOIN dim_date d
    ON f.date_id = d.date_id
JOIN dim_location l
    ON f.location_id = l.location_id
JOIN dim_restaurant r
    ON f.restaurant_id = r.restaurant_id
JOIN dim_category c
    ON f.category_id = c.category_id
JOIN dim_dish di
    ON f.dish_id = di.dish_id;

-- KPI Development
-- Total Orders

SELECT COUNT(*) AS Total_Orders
FROM fact_swiggy_orders;

-- Total Revenue (INR Million)

SELECT
CONCAT(
ROUND(SUM(Price_INR)/1000000,2),
' INR Million'
) AS Total_Revenue
FROM fact_swiggy_orders;

-- Average Dish Price

SELECT
CONCAT(
ROUND(AVG(Price_INR),2),
' INR'
) AS Avg_Dish_Price
FROM fact_swiggy_orders;

-- Average Rating

SELECT
ROUND(AVG(Rating),2) AS Avg_Rating
FROM fact_swiggy_orders;

-- Combining all four queries together in KPI

SELECT
    COUNT(*) AS Total_Orders,
    ROUND(SUM(Price_INR) / 1000000, 2) AS Revenue_Million,
    ROUND(AVG(Price_INR), 2) AS Avg_Dish_Price,
    ROUND(AVG(Rating), 2) AS Avg_Rating
FROM fact_swiggy_orders;

-- Monthly Order Trends

SELECT
    d.Year,
    d.Month,
    d.Month_Name,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY
    d.Year,
    d.Month,
    d.Month_Name
ORDER BY
    COUNT(*) DESC;
    
    
-- Monthly Revenue

SELECT
    d.Year,
    d.Month,
    d.Month_Name,
    ROUND(SUM(f.Price_INR),2) AS Total_Revenue
FROM fact_swiggy_orders f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY
    d.Year,
    d.Month,
    d.Month_Name
ORDER BY
    SUM(f.Price_INR) DESC;
    
-- Quarterly Order Trends

SELECT
    d.Year,
    d.Quarter,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY
    d.Year,
    d.Quarter
ORDER BY
    COUNT(*) DESC;
    
-- Year-wise Trend

SELECT
    d.Year,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY
    d.Year
ORDER BY
    COUNT(*) DESC;

-- Orders by Day of Week

SELECT
    DAYNAME(d.Full_Date) AS Day_Name,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY
    DAYOFWEEK(d.Full_Date),
    DAYNAME(d.Full_Date)
ORDER BY
    DAYOFWEEK(d.Full_Date);
    
-- Top 10 Cities by Revenue

SELECT
    l.City,
    ROUND(SUM(f.Price_INR),2) AS Total_Revenue
FROM fact_swiggy_orders f
JOIN dim_location l
    ON l.location_id = f.location_id
GROUP BY
    l.City
ORDER BY
    Total_Revenue DESC
LIMIT 10;

-- Revenue Contribution by States

SELECT
    l.State,
    ROUND(SUM(f.Price_INR),2) AS Total_Revenue
FROM fact_swiggy_orders f
JOIN dim_location l
    ON l.location_id = f.location_id
GROUP BY
    l.State
ORDER BY
    Total_Revenue DESC;

-- Top 10 Restaurants by Revenue

SELECT
    r.Restaurant_Name,
    ROUND(SUM(f.Price_INR),2) AS Total_Revenue
FROM fact_swiggy_orders f
JOIN dim_restaurant r
    ON r.restaurant_id = f.restaurant_id
GROUP BY
    r.Restaurant_Name
ORDER BY
    Total_Revenue DESC
LIMIT 10;

-- Top Categories by Order Volume

SELECT
    c.Category,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_category c
    ON f.category_id = c.category_id
GROUP BY
    c.Category
ORDER BY
    Total_Orders DESC;
    
-- Most Ordered Dishes

SELECT
    d.Dish_Name,
    COUNT(*) AS Order_Count
FROM fact_swiggy_orders f
JOIN dim_dish d
    ON f.dish_id = d.dish_id
GROUP BY
    d.Dish_Name
ORDER BY
    Order_Count DESC;

-- Cuisine Performance

SELECT
    c.Category,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(f.Rating),2) AS Avg_Rating
FROM fact_swiggy_orders f
JOIN dim_category c
    ON f.category_id = c.category_id
GROUP BY
    c.Category
ORDER BY
    Total_Orders DESC;

-- Efficient method to Top 10 Restaurants by Orders

SELECT
    r.Restaurant_Name,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_restaurant r
    ON r.restaurant_id = f.restaurant_id
GROUP BY
    r.Restaurant_Name
ORDER BY
    Total_Orders DESC
LIMIT 10;

-- Customer Spending Insights

SELECT
    CASE
        WHEN Price_INR < 100 THEN 'Under 100'
        WHEN Price_INR BETWEEN 100 AND 199 THEN '100 - 199'
        WHEN Price_INR BETWEEN 200 AND 299 THEN '200 - 299'
        WHEN Price_INR BETWEEN 300 AND 499 THEN '300 - 499'
        ELSE '500+'
    END AS Price_Range,

    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders

GROUP BY
    CASE
        WHEN Price_INR < 100 THEN 'Under 100'
        WHEN Price_INR BETWEEN 100 AND 199 THEN '100 - 199'
        WHEN Price_INR BETWEEN 200 AND 299 THEN '200 - 299'
        WHEN Price_INR BETWEEN 300 AND 499 THEN '300 - 499'
        ELSE '500+'
    END
ORDER BY Total_Orders DESC;

-- Rating Distribution

SELECT
    Rating,
    COUNT(*) AS Rating_Count

FROM fact_swiggy_orders

GROUP BY Rating

ORDER BY COUNT(*) DESC;

-- Cleaner Version

SELECT
    Price_Range,
    COUNT(*) AS Total_Orders
FROM (
    SELECT
        CASE
            WHEN Price_INR < 100 THEN 'Under 100'
            WHEN Price_INR BETWEEN 100 AND 199 THEN '100 - 199'
            WHEN Price_INR BETWEEN 200 AND 299 THEN '200 - 299'
            WHEN Price_INR BETWEEN 300 AND 499 THEN '300 - 499'
            ELSE '500+'
        END AS Price_Range
    FROM fact_swiggy_orders
) AS price_buckets
GROUP BY Price_Range
ORDER BY Total_Orders DESC;

