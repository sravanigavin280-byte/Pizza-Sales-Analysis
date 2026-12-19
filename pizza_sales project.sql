



create table Pizza_sales(
order_details_id int,
order_id int,
pizza_id varchar,
quantity numeric,
order_date date,
order_time time,
unit_price decimal(8,2),
total_price decimal(8,2),
pizza_size char(5),
pizza_category varchar,
pizza_ingredients varchar,
pizza_name varchar
);


select order_details_id,order_id,pizza_id,quantity,order_date,order_time,unit_price,total_price,pizza_size,pizza_category,pizza_ingredients,pizza_name
,count(*) as duplicates
from pizza_sales
group by order_details_id,order_id,pizza_id,quantity,order_date,order_time,unit_price,total_price,pizza_size,pizza_category,pizza_ingredients,pizza_name
having count(*) >1;

with ranked as(
select ctid,row_number() over(partition by order_id,
pizza_id,
quantity,
order_date,
order_time
ORDER BY order_details_id
)as ranking
from pizza_sales
)
delete from pizza_sales
where ctid in(
select ctid from ranked
where ranking>1
);


select * from pizza_sales
where pizza_id is null


select* from Pizza_sales;
  
select * 
  from pizza_sales 
  where order_id is null

drop table if exists pizza_table;

create table pizza_table(
pizza_id varchar(50) primary key,
pizza_size varchar(50),
pizza_category varchar (150),
pizza_ingredients text,
pizza_name varchar(150),
unit_price numeric(10,2)
);


INSERT INTO pizza_table
(pizza_id,pizza_size,pizza_category,pizza_ingredients,pizza_name,unit_price)
SELECT DISTINCT
pizza_id,
pizza_size,
pizza_category,
pizza_ingredients,
pizza_name,
unit_price
FROM Pizza_sales;


create table order_table(
order_details_id int primary key,
order_id int,
pizza_id varchar(50),
quantity int,
order_date date,
order_time time,
total_price numeric(10,2),
FOREIGN KEY (pizza_id)
REFERENCES PIZZA_TABLE(Pizza_id)
);

 insert into order_table
 (order_details_id,order_id,pizza_id,quantity,order_date,order_time,total_price)
 select 
 order_details_id,
 order_id,
 pizza_id,
 quantity,
 order_date,
 order_time,
 total_price
 from pizza_sales;

SELECT * FROM pizza_table;

SELECT *FROM order_table;


SELECT pizza_id, COUNT(*)
FROM pizza_table
GROUP BY pizza_id
HAVING COUNT(*) > 1;

--What is the total revenue generated from pizza sales?

SELECT sum(total_price) as total_revenue
 FROM pizza_table p
 join 
 order_table o
 on p.pizza_id=o.pizza_id;


 select sum(total_price) as total_revenue 
 from order_table

--How many total orders were placed?

select count(distinct order_id) as total_orders
from pizza_table p
join 
order_table o
on p.pizza_id=o.pizza_id

--simple way

SELECT COUNT(DISTINCT order_id) as total_orders 
FROM order_table;

--How many pizzas were sold?

SELECT COUNT(o.pizza_id) as pizza_count
from pizza_table p
join order_table o
on p.pizza_id = o.pizza_id;

--What is the Average Order Value (AOV)?

SELECT sum(o.total_price)/count(distinct o.order_id) as AOV
from pizza_table p
join order_table  o
on p.pizza_id=o.pizza_id

--What is the average number of pizzas per order?

select 
sum(o.quantity)/count(distinct o.order_id) as avg_num
from order_table o;

--Which pizza category generates the most revenue?

SELECT p.pizza_category,SUM(o.total_price) as revenue
FROM pizza_table p
JOIN order_table o
ON p.pizza_id=o.pizza_id
GROUP BY p.pizza_category
ORDER BY revenue DESC
LIMIT 1;

--Which pizza is the best-selling by quantity?

SELECT p.pizza_name,SUM(o.quantity) as best_selling
FROM pizza_table p
JOIN order_table o
ON p.pizza_id=o.pizza_id
GROUP BY p.pizza_name
ORDER BY SUM(O.quantity) DESC
limit 1;

--Which pizza generates the highest revenue?

SELECT pizza_name,SUM(O.TOTAL_PRICE) AS REVENUE
 FROM PIZZA_TABLE P
 JOIN ORDER_TABLE O
 ON p.pizza_id=o.pizza_id
 GROUP BY pizza_name
 ORDER BY SUM(o.total_price) DESC
 LIMIT 1;

--Which pizzas are underperforming?

SELECT p.pizza_name,sum(o.total_price) as total_price
from pizza_table p
join order_table o
on p.pizza_id=o.pizza_id
group by p.pizza_name
having sum(o.total_price)< (select avg(total_price) from(
select p.pizza_name
,sum(o.total_price) as total_price
from pizza_table p
join order_table o
on p.pizza_id=o.pizza_id
group by p.pizza_name
)
pizza
)
order by total_price;

--Which day of the week has the highest number of orders?

SELECT EXTRACT(DOW FROM O.ORDER_DATE)as day_num,TRIM(TO_CHAR(o.order_date,'Day'))day_of_week
,COUNT(DISTINCT o.order_id) highest_number
 FROM order_table o
 GROUP BY EXTRACT(DOW FROM O.ORDER_DATE),TRIM(TO_CHAR(o.order_date,'Day'))
 ORDER BY highest_number DESC
 LIMIT 1;


 --Which month has the highest revenue?

SELECT EXTRACT(MONTH FROM o.order_date)as Month_num,TRIM(to_char(o.order_date,'Month'))as month,
SUM(o.total_price) AS revenue
FROM order_table o
GROUP BY EXTRACT(MONTH FROM o.order_date),TRIM(to_char(o.order_date,'Month'))
ORDER BY revenue DESC
LIMIT 1;

--What are the peak ordering hours?

SELECT EXTRACT(Hour FROM o.order_time)as hours
,COUNT(DISTINCT
o.order_id) as total_orders
FROM order_table o
GROUP BY EXTRACT(Hour FROM o.order_time)
ORDER BY total_orders DESC;

--Which hours generate the highest revenue?


SELECT EXTRACT(HOUR FROM o.order_time) as Hours,
SUM(o.total_price)as revenue
FROM order_table o
GROUP BY EXTRACT(HOUR FROM o.order_time)
ORDER BY revenue DESC;

--What percentage of total sales comes from each pizza category?

SELECT p.pizza_category,ROUND(SUM(o.total_price)*100.0/
(
SELECT SUM(o.total_price)FROM ORDER_TABLE O
),
2
)||'%'as percentage
from pizza_table p
join order_table o
ON p.pizza_id=o.pizza_id
group by p.pizza_category
ORDER BY percentage desc;

--Which pizza size is most popular?

SELECT p.pizza_size,sum(o.quantity) as Most_popular
FROM pizza_table p
JOIN order_table o
ON p.pizza_id=o.pizza_id
GROUP BY p.pizza_size
order by most_popular DESC
LIMIT 1;

--Which pizza size generates the highest revenue?

SELECT p.pizza_size,SUM(o.total_price) as total_revenue
  FROM pizza_table p
  JOIN order_table o
  ON p.pizza_id=o.pizza_id
  GROUP BY p.pizza_size
 ORDER BY total_revenue DESC
 LIMIT 1;

--Which pizza never had an order?

select distinct p.pizza_name 
from pizza_table p
left join order_table o
on p.pizza_id=o.pizza_id
where o.pizza_id is null;

--Which pizza never had an order?

select p.pizza_id,p.pizza_name 
from pizza_table p
left join order_table o
on p.pizza_id=o.pizza_id
where o.pizza_id is null;


--Which pizza size was never ordered?
 
select distinct p.pizza_size 
from pizza_table p
left join order_table o
on p.pizza_id=o.pizza_id
where o.pizza_id is null;


--Find the time difference between a pizza's first and latest order.

SELECT p.pizza_id,MIN(o.order_date) as first_order,
MAX(o.order_date)as latest_order,
MAX(o.order_date)-MIN(o.order_date) as time_difference
from
pizza_table p
JOIN order_table o
ON P.pizza_id=o.pizza_id
GROUP BY p.pizza_id;

--Find each pizza ordered during the last 7 available days and count how many orders each pizza had.

SELECT p.pizza_name,max(o.order_date) as order_date,count(o.order_id) as order_count
FROM pizza_table p
join order_table o
on p.pizza_id=o.pizza_id
where o.order_date>= (SELECT MAX(o2.order_date) - interval '7days' FROM 
order_table o2
)group by p.pizza_name;

--Find the first order for each pizza.

SELECT pizza_name,MIN(o.order_date) as first_order
FROM pizza_table p
JOIN order_table o
ON p.pizza_id=o.pizza_id
GROUP BY pizza_name;

--Find the latest order for each pizza.

SELECT p.pizza_name,MAX(O.order_date)as latest_order
FROM pizza_table p
JOIN order_table o
ON p.pizza_id=o.pizza_id
GROUP BY p.pizza_name;

--Find the second order for each pizza.

select sec_order.pizza_name,sec_order.pizza_category,sec_order.order_date,sec_order.order_time 
from
(
select p.pizza_name,p.pizza_category,o.order_date,o.order_time,
ROW_NUMBER()OVER(PARTITION BY p.pizza_name ORDER BY o.order_date ASC,o.order_time asc)AS second_order
FROM pizza_table p
JOIN order_table o
ON p.pizza_id=o.pizza_id
)sec_order
WHERE second_order =2;

--Find the first 3 orders for each pizza.

SELECT t.pizza_name,t.order_date,t.order_time
FROM(
SELECT p.pizza_name,o.order_date,o.order_time,
ROW_NUMBER()OVER(PARTITION BY p.pizza_name ORDER BY o.order_date asc,o.order_time ) as first_3order
FROM pizza_table p
JOIN order_table o
ON p.pizza_id=o.pizza_id
)t
where first_3order<=3;


--Find the top 3 pizzas by total revenue.

SELECT p.PIZZA_NAME,sum(o.total_price) as total_revenue
  from pizza_table p
  join order_table o
  on p.pizza_id=o.pizza_id
  group by p.pizza_name
  order by total_revenue desc
   limit 3;

--Total number of orders

select count(order_details_id) from order_table

--Total pizzas sold

select sum(quantity) from order_table;

--Total revenue

select sum(total_price) from order_table;

--Average Order Value

select 
sum(total_price)/count(distinct order_id) as aov
from order_table;

--Sales by pizza category

select p.pizza_category,sum(o.total_price) as total_revenue
from pizza_table p
join order_table o
on p.pizza_id=o.pizza_id
GROUP BY p.pizza_category
order by total_revenue desc
limit 1;

--Sales by month/day

select extract(month from order_date) as month,
trim(to_char(order_date,'Month'))as month_name,
sum(total_price)as revenue
from order_table
group by extract(month from order_date),
trim(to_char(order_date,'Month'))
order by revenue desc
limit 1;

--Sales by day

SELECT order_date,sum(total_price) as revenue
FROM order_table
group by order_date
order by revenue desc;

--Top-selling pizza

SELECT P.pizza_name,SUM(O.total_price) as top_selling
FROM Pizza_table p
join order_table o
on p.pizza_id=o.pizza_id
group by p.pizza_name
order by top_selling desc
limit 1;

--Top 3 pizzas by revenue

SELECT Pizza_name,SUM(o.total_price)as revenue
FROM PIZZA_TABLE p
JOIN ORDER_TABLE o
ON p.pizza_id=o.pizza_id
group by pizza_name
order by revenue desc
limit 3;

--Top 5 pizzas by quantity sold

SELECT p.pizza_name,sum(o.quantity) as sold
from pizza_table p
join order_table o
on p.pizza_id=o.pizza_id
group by pizza_name
order by sold desc
limit 5;

--Category contributing the highest revenue

select p.pizza_category,sum(o.total_price) as revenue 
from pizza_table p
join order_table o
on p.pizza_id=o.pizza_id
group by p.pizza_category
order by revenue desc 
limit 1;

--Average pizzas per order

SELECT sum(o.quantity) as sold, 
count(distinct o.order_id) as orders,
sum(o.quantity)/count(distinct o.order_id) as avg_pizzaper_order
from pizza_table p
join
order_table o 
on p.pizza_id=o.pizza_id;

--Revenue percentage by category

SELECT p.pizza_category,ROUND(sum(o.total_price)*100.0/
(select sum(o.total_price) from order_table o),2)as revenue_percentage
from pizza_table p
join order_table o
on p.pizza_id=o.pizza_id
group by p.pizza_category
order by revenue_percentage desc 
limit 1;

--Month with highest revenue

SELECT EXTRACT(month from o.order_date)as month,
trim(to_char(order_date,'month')) as month_name,
sum(o.total_price) as revenue
FROM pizza_table p
join order_table o
on p.pizza_id=o.pizza_id
group by EXTRACT(month from o.order_date),
trim(to_char(order_date,'month'))
order by revenue desc
limit 1;

--Top pizza for each category

with pizza_revenue as(
select p.pizza_name,
p.pizza_category,
sum(o.total_price) as revenue 
from  pizza_table p
join order_table o 
on p.pizza_id=o.pizza_id
group by p.pizza_name,
p.pizza_category
),
ranked_pizza as(
select 
pizza_name,
pizza_category,
revenue,
row_number()
over(partition by pizza_category order by revenue desc) as rank
from pizza_revenue
)
select pizza_name,
pizza_category,
revenue 
from ranked_pizza
where rank =1
order by pizza_category;

--Bottom 5 pizzas by revenue

SELECT p.pizza_name,SUM(o.total_price) as revenue
FROM pizza_table p
JOIN order_table o
ON p.pizza_id=o.pizza_id
GROUP BY p.pizza_name
ORDER BY revenue asc
limit 5;


--Running/cumulative revenue

with month_sales as(
 SELECT extract(month from o.order_date)as month,
 sum(o.total_price) as revenue
 from order_table  o
 group by extract(month from order_date)
 )
 select month,revenue,
 sum(revenue)over(order by month asc) as running_total
 from month_sales;


--Month-over-month revenue growth

with month_sales as(
select extract(month from order_date) as month,
sum(total_price) as revenue
 from order_table 
 group by extract(month from order_date)
)
select 
month,revenue,
lag(revenue)over(order by month) as previous_month_sales,
round((revenue-lag(revenue)over(order by month))*100.0/lag(revenue)over(order by month),2) as growth
from month_sales;


--Percentage contribution of each pizza to total revenue

select p.pizza_name,round(sum(o.total_price)*100.0/
(select sum(o.total_price) from order_table o),2)||'%'as percentage
FROM pizza_table p
join order_table o 
on p.pizza_id=o.pizza_id
 group by p.pizza_name;

--Find pizzas whose revenue is above the category average

with pizza_revenue as(
select pizza_name,pizza_category,sum(o.total_price)as revenue
from pizza_table p
join
order_table o
on p.pizza_id=o.pizza_id
group by pizza_name,pizza_category
),
category_avg as(
select pizza_name,
pizza_category,
revenue,
avg(revenue)over(partition by pizza_category) as avg_cat
from pizza_revenue
)
select pizza_name,pizza_category,revenue,avg_cat
from category_avg
where revenue>avg_cat;

--Rank pizzas within each category

with pizza_rank as(
select p.pizza_name,p.pizza_category,sum(total_price) as revenue
from pizza_table p
join order_table o
on p.pizza_id=o.pizza_id
group by pizza_name,p.pizza_category
),ranking as(
select pizza_name,pizza_category,revenue,
rank()over(partition by pizza_category order by revenue desc) as rnk
 from pizza_rank
 )
 select pizza_name,
 pizza_category,revenue,
 rnk
 from ranking;


 --Find the highest-revenue pizza for each month
 
with monthly_sales as(
 SELECT extract(Month from o.order_date)as month,
 p.pizza_name,sum(o.total_price) as revenue 
  from pizza_table p
join order_table o
on p.pizza_id=o.pizza_id 
group by extract(Month from o.order_date),
 p.pizza_name
),month_rank as (
select pizza_name,month,revenue,
row_number()over(partition by month order by revenue desc)as highest_revenue 
from monthly_sales 
)
select pizza_name,month,revenue,highest_revenue
from month_rank
where highest_revenue=1;

/*The restaurant manager wants to know which hour of the day has the
highest number of pizza orders. How would you find the peak order hour using SQL?*/


select extract(hour from o.order_time) as peak_time,
 count(distinct o.order_id) as num_of_order
 from pizza_table p
 join order_table o
 on p.pizza_id=o.pizza_id
 group by extract(hour from order_time)
 order by num_of_order desc
 limit 1;
 



SELECT * FROM pizza_table;

SELECT *FROM order_table;