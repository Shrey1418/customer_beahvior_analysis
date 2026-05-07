SELECT * FROM retail_data limit 20;

-- Total revenue genrated by male and female 

SELECT gender,SUM(`purchase amount`) as revenue 
FROM retail_data
GROUP BY gender;

-- Which customers used a discount but still spent more than the average purchase amount?

SELECT customer_id,`purchase amount` 
FROM retail_data
WHERE `purchase amount` >= (SELECT AVG(`purchase amount`) FROM retail_data) 
AND discount_applied = 'YES' ;

-- Which are the top 5 products with the highest average review rating

SELECT item_purchased, ROUND(AVG(review_rating),2) as "Average Rating"
FROM retail_data
GROUP BY item_purchased
ORDER BY AVG(review_rating) DESC
LIMIT 5;

-- Compare the average purchase amounts between standard and express shipping 

SELECT ROUND(AVG(`purchase amount`),2) AS "Average Purchase Amount", shipping_type
FROM retail_data
WHERE shipping_type IN ('Standard','Express')
GROUP BY shipping_type;

-- Do subscribed customers spend more? Compare average spend and total revenue between subscribers
-- and non-subscribers 

SELECT subscription_status, 
COUNT(customer_id) as Total_Customers,
ROUND(AVG(`purchase amount`),2) AS "Average_Spend",
ROUND(SUM(`purchase amount`),2) AS "Total_Revenue"
FROM retail_data
GROUP BY subscription_status
ORDER BY Total_Revenue,Average_Spend DESC;

-- Which 5 products have the highest percentage of purchases with discounts applied 
SELECT item_purchased,
ROUND(SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END)/COUNT(*) * 100,2) AS discount_rate 
FROM retail_data
GROUP BY item_purchased
ORDER BY discount_rate DESC 
LIMIT 5;

-- Segment customers into New, Returning, and Loyal based on their Total number of previous purchases,
-- and show the count of each segment

WITH customer_type as (
SELECT customer_id, previous_purchases,
CASE
    WHEN previous_purchases = 1 THEN 'New'
    WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Returning'
    ELSE 'Loyal'
    END AS customer_segment
    FROM retail_data
)
SELECT customer_segment, COUNT(*) as 'Number of Customers'
FROM customer_type
GROUP BY customer_segment;

-- What are the top 3 most purchased products within each cateogory

WITH item_count AS ( 
    SELECT category, item_purchased, COUNT(customer_id) as total_orders,
    ROW_NUMBER() OVER (PARTITION BY category ORDER BY COUNT(customer_id) DESC) AS item_rank 
    FROM retail_data 
    GROUP BY category, item_purchased 
) 
SELECT item_rank, category, item_purchased, total_orders 
FROM item_count 
WHERE item_rank <= 3;

-- Are customers who are repeat buyers (more than 5 purchases) also likely to subscribe

SELECT subscription_status,
COUNT(customer_id) AS Repeat_Buyers
FROM retail_data
WHERE previous_purchases > 5
GROUP BY subscription_status;

-- What is the revenue contribution of each age group 
SELECT age_group, SUM(`purchase amount`) AS Revenue_Contribution
FROM retail_data
GROUP BY age_group
ORDER BY Revenue_Contribution DESC;