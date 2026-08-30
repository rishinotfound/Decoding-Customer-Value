
CREATE DATABASE IF NOT EXISTS retail_analytics;
USE retail_analytics;


DROP TABLE IF EXISTS customer_shopping_data;


CREATE TABLE customer_shopping_data (
    `Customer ID` INT,
    `Age` INT,
    `Gender` VARCHAR(50),
    `Item Purchased` VARCHAR(100),
    `Category` VARCHAR(100),
    `Purchase Amount (USD)` DECIMAL(10,2),
    `Location` VARCHAR(100),
    `Size` VARCHAR(20),
    `Color` VARCHAR(50),
    `Season` VARCHAR(50),
    `Review Rating` DECIMAL(3,2),
    `Subscription Status` VARCHAR(10),
    `Shipping Type` VARCHAR(50),
    `Discount Applied` VARCHAR(10),
    `Promo Code Used` VARCHAR(10),
    `Previous Purchases` INT,
    `Payment Method` VARCHAR(50),
    `Frequency of Purchases` VARCHAR(50)
);

-- Low Value Diffrentation
USE retail_analytics;

WITH customer_metrics AS (
    SELECT 
        `Customer ID`,
        `Gender`,
        AVG(`Age`) AS avg_age,
        COUNT(*) AS total_transactions,
        SUM(`Purchase Amount (USD)`) AS total_spent,
        AVG(`Purchase Amount (USD)`) AS aov,
        AVG(`Review Rating`) AS avg_rating
    FROM customer_shopping_data
    GROUP BY `Customer ID`, `Gender`
)
SELECT 
    CASE 
        WHEN total_spent >= 1500 THEN 'High-Value Tier'
        WHEN total_spent BETWEEN 500 AND 1499 THEN 'Mid-Value Tier'
        ELSE 'Low-Value Tier'
    END AS customer_value_segment,
    COUNT(*) AS total_customers,
    ROUND(AVG(avg_age), 1) AS average_age,
    ROUND(AVG(total_transactions), 1) AS purchase_frequency,
    ROUND(AVG(aov), 2) AS avg_order_value,
    ROUND(AVG(avg_rating), 2) AS average_review_rating
FROM customer_metrics
GROUP BY customer_value_segment
ORDER BY avg_order_value DESC;

-- Strongest repeat purchase profiles
USE retail_analytics;

SELECT 
    `Subscription Status`,
    `Frequency of Purchases`,
    `Gender`,
    COUNT(DISTINCT `Customer ID`) AS unique_customers,
    ROUND(AVG(`Previous Purchases`), 1) AS avg_historical_purchases,
    ROUND(SUM(`Purchase Amount (USD)`), 2) AS total_revenue
FROM customer_shopping_data
GROUP BY `Subscription Status`, `Frequency of Purchases`, `Gender`
ORDER BY avg_historical_purchases DESC;

-- Seasonality,Category and Tenure
USE retail_analytics;

SELECT 
    `Season`,
    `Category`,
    COUNT(*) AS units_sold,
    ROUND(AVG(`Previous Purchases`), 1) AS avg_customer_tenure_score,
    CASE 
        WHEN AVG(`Previous Purchases`) < 15 THEN 'Attracts Low-Tenure/New Customers'
        WHEN AVG(`Previous Purchases`) >= 25 THEN 'Driven by High-Tenure Loyalists'
        ELSE 'Balanced Core Segment'
    END AS segment_behavior_signal
FROM customer_shopping_data
GROUP BY `Season`, `Category`
ORDER BY `Season`, avg_customer_tenure_score ASC;

-- Organic vs Discount-Driven Geography
USE retail_analytics;

SELECT 
    `Location`,
    COUNT(*) AS total_orders,
    ROUND(SUM(CASE WHEN `Discount Applied` = 'Yes' OR `Promo Code Used` = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS discount_order_pct,
    ROUND(AVG(`Purchase Amount (USD)`), 2) AS avg_spend_per_order,
    CASE 
        WHEN SUM(CASE WHEN `Discount Applied` = 'Yes' OR `Promo Code Used` = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) > 50.0 THEN 'Discount-Driven Volume'
        ELSE 'Organic Demand'
    END AS geographic_demand_type
FROM customer_shopping_data
GROUP BY `Location`
ORDER BY discount_order_pct ASC;

-- Shipping Preferences & Cart Abandonment Review Scores
USE retail_analytics;

SELECT 
    `Shipping Type`,
    `Payment Method`,
    COUNT(*) AS volume_of_orders,
    ROUND(AVG(`Purchase Amount (USD)`), 2) AS avg_basket_value,
    ROUND(AVG(`Review Rating`), 2) AS customer_satisfaction_rating,
    ROUND(SUM(CASE WHEN `Review Rating` >= 4.5 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS five_star_percentage
FROM customer_shopping_data
GROUP BY `Shipping Type`, `Payment Method`
ORDER BY customer_satisfaction_rating DESC;