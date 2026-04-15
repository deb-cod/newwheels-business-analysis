/*

-----------------------------------------------------------------------------------------------------------------------------------
													    Guidelines
-----------------------------------------------------------------------------------------------------------------------------------

The provided document is a guide for the project. Follow the instructions and take the necessary steps to finish
the project in the SQL file			

-----------------------------------------------------------------------------------------------------------------------------------
                                                         Queries
                                               
-----------------------------------------------------------------------------------------------------------------------------------*/


/*

HERE DATABASE USED IS: vehdb

*/

use vehdb;



/*-- QUESTIONS RELATED TO CUSTOMERS
     [Q1] What is the distribution of customers across states?
     Hint: For each state, count the number of customers.*/

	select state, count(customer_id) as number_of_customers from customer_t group by state order by state;
-- ---------------------------------------------------------------------------------------------------------------------------------

/* [Q2] What is the average rating in each quarter?
-- Very Bad is 1, Bad is 2, Okay is 3, Good is 4, Very Good is 5.
*/

	with feed_back as
    (
		select quarter_number, 
			case
				when customer_feedback = 'very good' then 5
				when customer_feedback = 'good' then 4
				when customer_feedback = 'okay' then 3
				when customer_feedback = 'bad' then 2
				when customer_feedback = 'very bad' then 1
			end
            as feedback_num
        from order_t 
    )
    
    select quarter_number, avg(feedback_num) as average_feedback from feed_back group by quarter_number order by quarter_number;


-- ---------------------------------------------------------------------------------------------------------------------------------

/* [Q3] Are customers getting more dissatisfied over time?

Hint: Need the percentage of different types of customer feedback in each quarter. 
	  determine the number of customer feedback in each category as well as the total number of customer feedback in each quarter.
	  And find out the percentage of different types of customer feedback in each quarter.
      Eg: (total number of very good feedback/total customer feedback)* 100 gives you the percentage of very good feedback.
*/
      
with customer_feedback as
    (
		select quarter_number, 
			sum(
            case 
				when customer_feedback = 'very good' then 1 else 0
            end
            ) as total_very_good,
            
            sum(
            case 
				when customer_feedback = 'good' then 1 else 0
            end
            ) as total_good,
            
            sum(
            case 
				when customer_feedback = 'okay' then 1 else 0
            end
            ) as total_okay,
            
            sum(
            case 
				when customer_feedback = 'bad' then 1 else 0
            end
            ) as total_bad,
            
            sum(
            case 
				when customer_feedback = 'very bad' then 1 else 0
            end
            ) as total_very_bad,
            
            count(customer_feedback) AS total_feedbacks
            
        from order_t group by quarter_number order by quarter_number
    )
    
    select quarter_number,
		(total_very_good/total_feedbacks)*100 as very_good_percentage,
        (total_good/total_feedbacks)*100 as good_percentage,
        (total_okay/total_feedbacks)*100 as okay_percentage,
        (total_bad/total_feedbacks)*100 as bad_percentage,
        (total_very_bad/total_feedbacks)*100 as very_bad_percentage
	from customer_feedback;
-- ---------------------------------------------------------------------------------------------------------------------------------

/*[Q4] Which are the top 5 vehicle makers preferred by the customer.

Hint: For each vehicle make what is the count of the customers.*/

	select product.vehicle_maker, count(cust.customer_id) as total_customer from product_t product
	join order_t ord on product.product_id = ord.product_id
	join customer_t cust on ord.customer_id = cust.customer_id
	group by product.vehicle_maker
	order by total_customer desc
	limit 5
	;

-- ---------------------------------------------------------------------------------------------------------------------------------

/*[Q5] What is the most preferred vehicle make in each state?
*/
 
	with state_vehicle_rank as
    (
		select
			  cust.state,
			  product.vehicle_maker,
			  count(cust.customer_id) as number_of_customer,
			  rank() over (partition by state order by count(customer_id) DESC) ranking
			  from product_t product
		join order_t ord on product.product_id = ord.product_id
		join customer_t cust on ord.customer_id = cust.customer_id
		group by state, vehicle_maker
    )
    
    select state, vehicle_maker from state_vehicle_rank where ranking = 1;


-- ---------------------------------------------------------------------------------------------------------------------------------

/*QUESTIONS RELATED TO REVENUE and ORDERS 

-- [Q6] What is the trend of number of orders by quarters?

Hint: Count the number of orders for each quarter.*/

	select quarter_number, count(order_id) as total_orders from order_t group by quarter_number order by quarter_number;

-- ---------------------------------------------------------------------------------------------------------------------------------

/* [Q7] What is the quarter over quarter % change in revenue? 

Hint: Quarter over Quarter percentage change in revenue means what is the change in revenue from the subsequent quarter to the previous quarter in percentage.
      
*/
      
	with quarter_revenue as
    (
		select quarter_number,
        sum(quantity * (vehicle_price*(1-discount/100))) as total_revenue
        from order_t group by quarter_number order by quarter_number
    ),
    previous_quarter_revenue as
    (
		select quarter_number,
			total_revenue,
			lag(total_revenue) over() as previous_quarter_revenue_value
		from quarter_revenue
    )
    
    select quarter_number, total_revenue, previous_quarter_revenue_value,
    ((total_revenue - previous_quarter_revenue_value) / previous_quarter_revenue_value) as previous_quarter_revenue_percentage
    from previous_quarter_revenue;


-- ---------------------------------------------------------------------------------------------------------------------------------

/* [Q8] What is the trend of revenue and orders by quarters?

Hint: Find out the sum of revenue and count the number of orders for each quarter.*/

	select quarter_number, sum(quantity * (vehicle_price*(1-discount/100))) as total_revenue, count(order_id) as total_order
    from order_t
    group by quarter_number order by quarter_number;

-- ---------------------------------------------------------------------------------------------------------------------------------

/* QUESTIONS RELATED TO SHIPPING 
    [Q9] What is the average discount offered for different types of credit cards?

Hint: Find out the average of discount for each credit card type.*/

	select cust.credit_card_type, avg(ord.discount) as average_discount_percentage
	from order_t ord 
	join customer_t cust on ord.customer_id = cust.customer_id
	group by credit_card_type
	order by average_discount_percentage;



-- ---------------------------------------------------------------------------------------------------------------------------------

/* [Q10] What is the average time taken to ship the placed orders for each quarters?
	Hint: Use the dateiff function to find the difference between the ship date and the order date.
*/

	select quarter_number,
    avg(datediff(ship_date, order_date)) as average_shipping_time
    from order_t group by quarter_number order by quarter_number;
-- --------------------------------------------------------Done----------------------------------------------------------------------
-- ----------------------------------------------------------------------------------------------------------------------------------



