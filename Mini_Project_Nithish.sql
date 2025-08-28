SELECT *FROM CUSTOMERS;
SELECT * FROM PRODUCTS;
SELECT * FROM SALES;

/*1. Sales Performance by Region
● Question: What is the total sales amount by region?*/
select a.region,to_char(sum(b.sales),'9999999.99') as total_sales
FROM 
Customers as a
LEFT JOIN
sales as b 
ON a.customer_id=b.customer_id
GROUP BY a.region
ORDER BY total_sales DESC;


/*2. Top-Selling Products
● Question: Which products generated the most sales?*/
select a.sub_category as Products,to_char(sum(b.sales),'9999999.99') as total_sales
FROM 
products as a
LEFT JOIN
sales as b 
ON a.product_id=b.product_id
GROUP BY a.sub_category
ORDER BY total_sales DESC;


/*3. Discount Impact on Profit
● Question: How does the discount affect profit?*/
select 
    sum(sales) as total_revenue_without_discount,
    sum(sales - discount) as total_revenue_with_discount,
    sum(sales) - sum(sales - discount) as discount_impact_on_revenue
from 
    sales;



/*4. Sales by Customer Segment
● Question: How much sales does each customer segment contribute?*/
select a.segment,to_char(sum(b.sales),'9999999.99') as total_sales
FROM 
Customers as a
LEFT JOIN
sales as b 
ON a.customer_id=b.customer_id
GROUP BY a.segment
ORDER BY total_sales DESC;



/*5. Product Category Sales
● Question: What are the total sales for each product category?*/
select a.category,to_char(sum(b.sales),'9999999.99') as total_sales
FROM 
products as a
LEFT JOIN
sales as b 
ON a.product_id=b.product_id
GROUP BY a.category
ORDER BY total_sales DESC;



/*6. Customer Orders by Ship Mode
● Question: How many orders were shipped by each shipping mode?*/
select b.ship_mode,to_char(sum(b.sales),'9999999.99') as total_sales
FROM 
products as a
LEFT JOIN
sales as b 
ON a.product_id=b.product_id
GROUP BY ship_mode
ORDER BY total_sales DESC;



/*7. Sales by Date
● Question: What are the total sales for each month?*/

select to_char(order_date,'mm') as month, to_char(sum(sales),'9999999.99') as Total_sales 
from sales 
Group By month 
Order By month 



/*8. Customer Distribution by State
● Question: How many customers are there in each state?*/
select state,count(customer_name) as no_of_customers
from customers
group by state
order by state;



/*9. Top 5 Customers by Sales
● Question: Who are the top 5 customers in terms of total sales?*/
select a.customer_name,to_char(sum(b.sales),'999999.99') as total_sales
FROM
customers as a
INNER JOIN
sales as b
ON a.customer_id = b.customer_id
group by a.customer_name
order by total_sales desc; 



/*10. Product Performance in Subcategories
● Question: What is the total sales for each product subcategory?*/
select a.sub_category,to_char(sum(b.sales),'9999999.99') as total_sales
FROM 
products as a
LEFT JOIN
sales as b 
ON a.product_id=b.product_id
GROUP BY a.sub_category
ORDER BY total_sales DESC;



/*11. Rank Products by Sales
● Question: How can we rank products by their total sales within each product category?*/
select a.category,a.product_id,sum(b.sales) as total_sales, rank() over(partition by a.category order by sum(b.sales) desc) as rank 
FROM 
products as a
left join
sales as b 
ON a.product_id=b.product_id
group by a.category, a.product_id 
order by a.category, rank;



/*12. Cumulative Sales by Date
● Question: How can we calculate cumulative sales over time (running total) for each
product?*/
select order_date,product_id,sales,
sum(sales) over(partition by product_id order by order_date) as cumulative_sales
from sales
order by product_id, order_date;



/*13. Find Top 3 Customers by Profit
● Question: How can we find the top 3 customers based on profit within each region?*/
select customer_name,region,total_profit,rank
from
(
select a.customer_name,a.region,sum(b.profit) as total_profit, dense_rank() over(partition by a.region order by sum(b.profit) desc) as rank 
from customers as a
inner join sales as b
on a.customer_id = b.customer_id
group by customer_name,region
) as aa
where rank <= 3
order by region;



/*14. Average Sales by Segment with Row Number
● Question: How can we find the average sales for each segment and assign a row
number to each customer based on their sales?*/
select a.customer_name,a.segment,avg(b.sales) over (partition by a.segment ) as avg_sales,
row_number() over(partition by segment order by b.sales desc) as row_numbers
from customers as a
inner join sales as b
on a.customer_id = b.customer_id
group by segment,a.customer_name,b.sales



/*15. Difference in Sales Between Consecutive Days
● Question: How can we calculate the difference in sales between consecutive days for
each product?*/
select a.product_id,b.order_date,b.sales,
LAG(b.sales, 1, 0) OVER (PARTITION BY a.product_name ORDER BY b.order_date) as days_dif
from products as a
inner join sales as b
on a.product_id = b.product_id
order by product_id;



/*16. Find Percent of Total Sales by Region
● Question: How can we calculate the percentage of total sales contributed by each
region?*/
select a.region,to_char(sum(b.sales),'9999999.99') as total_sales,
to_char(sum(b.profit),'9999999.99') as total_profit,
round((sum(b.sales) * 100.0 / sum(sum(b.sales)) over ()), 2) as percentage_sales
from
customers as a
inner join
sales as b
on a.customer_id = b.customer_id
group by region
order by region



/*17. Calculate Moving Average of Sales
● Question: How can we calculate the moving average of sales over the last 3 orders for
each product?*/
select product_id,sales,order_date,
sum(sales) over(partition by product_id) as moving_average
from sales
group by sales,product_id,order_date



/*18. Find Largest and Smallest Order by Customer
● Question: How can we find the largest and smallest order (by sales) for each customer?*/
select customer_name ,min_sales,max_sales
from(
select a.customer_name,
min(b.sales) over(partition by a.customer_name) as min_sales,
max(b.sales) over(partition by a.customer_name) as max_sales
from
customers as a
inner join
sales as b
on a.customer_id = b.customer_id
) as a
group by customer_name,min_sales,max_sales
order by customer_name


/*19. Running Total of Profit by Customer
● Question: How can we calculate the running total of profit for each customer?*/
select
a.customer_name,order_date,b.profit,
sum(b.profit) over(order by order_date) as running_total
from
customers as a
inner join
sales as b
on a.customer_id = b.customer_id
order by order_date;



/*20. Calculate Dense Rank of Sales by Ship Mode
● Question: How can we assign a dense rank to each sale based on total sales, grouped
by ship mode?*/
select ship_mode,to_char(sum(sales),'99999999.99') as total_sales,
dense_rank() over(partition by ship_mode order by sales desc) as dense_ranks
from sales
group by ship_mode,sales










