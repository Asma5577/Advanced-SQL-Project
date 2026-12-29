

use ecommerce

-- 1. Identify the first and most recent order date for every customer.

select 
customer_id, 
min(order_date)[First order Date], 
Max(order_date)[Last order date] 
from orders
group by customer_id


-- 2. Calculate the number of orders placed each month.

select DATENAME(month, Order_date)[Month], COUNT(order_id)[Total Order] 
from orders
group by Month(Order_date), DATENAME(month, Order_date)
order by Month(Order_date) asc



-- 3. What is the average order value for each quarter?

select datename(QUARTER, order_date)[Quarter], round(AVG(order_total),2)[Avg Order] from orders
group by datename(quarter,order_date)


-- 4. Identify the number of new customers acquired each month (use signup_date)

select Datename(month, signup_date)[Month Name], count(customer_id)[Total_customers] from customers
where customer_segment = 'new'
group by Datename(month, signup_date),  MONTH(signup_date)
order by  MONTH(signup_date)


-- 5. Represent the year-over-year revenue growth percentage.

with CTE_Revenue as (
select YEAR(order_date)[Order Year], sum(order_total)[Current Year Revenue],
lag(sum(order_total)) over (order by YEAR(order_date))[Previous Year Revenue]
from orders
group by YEAR(order_date)
),
calculation as (
select 
[Order Year],
[Current Year Revenue],
CONCAT(ROUND((([Current Year Revenue]-[Previous Year Revenue])/nullif([Previous Year Revenue],0))*100, 2),'%')[YOY]
from CTE_Revenue
)
select * from calculation



-- 6. Give a list of the top 10 customers who generated the highest revenue and 
--calculate their percentage contribution to total revenue.

DECLARE @total_revenue DECIMAL(18,2);

SELECT
    @total_revenue = SUM(order_total)
FROM orders;

with top_10_customer as (
select TOP 10 Customer_id, sum(order_total)[Total Revenue] from orders 
group by Customer_id
order by sum(order_total) desc
)

SELECT
    *,
    concat(round(([Total Revenue]* 100) /@total_revenue,2),'%' )AS [Contribution in Revenue]
FROM top_10_customer;


-- 7. Identify customers who placed their first order within 30 days of signing up

select 
o.customer_id,
c.first_name,
c.signup_date,
min(o.order_date)[first Order], 
DATEDIFF(Day,c.signup_date, min(o.order_date))[Days Between] 
from orders o 
left join customers c 
on o.customer_id = c.customer_id
group by o.customer_id, first_name, c.signup_date
having  DATEDIFF(Day,c.signup_date, min(o.order_date)) <30


-- 8. Provide the monthly cancellation rate and compare it with the previous month.

DECLARE @total_order DECIMAL(18,2);
SELECT
    @total_order = count(order_id)
FROM orders;

With monthly_cancellation_count_table as (
select 
Datename(Month,order_date)[Month Name], 
MONTH(order_date)[Month Number], 
CAST(count(order_total) AS DECIMAL(18,2))[Monthly Cencelation]
from orders 
where order_status = 'Cancelled'
group by Datename(month, order_date), MONTH(order_date)
--order by MONTH(order_date) asc
), cancellation_rate_cte as (
select *,
concat(Cast(round(([Monthly Cencelation]/@total_order)*100,2) as decimal(18,2)), '%')[Cancellation Rate]
from monthly_cancellation_count_table)
select *,
lag([Cancellation Rate]) over(order by [month number])[Previous Month cancellation Rate]
from cancellation_rate_cte
