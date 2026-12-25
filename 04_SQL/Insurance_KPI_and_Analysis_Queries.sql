# Question solutions;  
# these question will be defining business overview
# Total number of Customers
SELECT COUNT(DISTINCT `Customer ID`) AS Total_Customers from customer_information;

# NUmber of Customer Those have atleast one policy
SELECT  COUNT(DISTINCT `Customer ID`) AS Policy_Customers FROM policy_details;

# Total number of policies
SELECT COUNT(DISTINCT `Policy ID`) as Total_Policies FROM policy_details;

# Total Claim amount from all policies
SELECT SUM(`Claim Amount`) as Total_Claim_Amount from claims;

# Total Coverage Amount
SELECT SUM(`Coverage Amount`) AS Total_Coverage FROM policy_details;
# Average Coverage amount
SELECT ROUND(AVG(`Coverage Amount`), 2) as Average_Coverage_Amount from policy_details;

# Total premium Amount
SELECT ROUND(SUM(`Premium Amount`), 2) AS Total_Premium FROM policy_details;

# Average Premium Amount
SELECT ROUND(AVG(`Premium Amount`), 2) AS Avg_Premium_Amount FROM policy_details;

# Active policy percentage
select 
	ROUND((SUM(CASE WHEN Status = 'Active' THEN 1 END) / COUNT(Status)) * 100, 2) AS Active_policies_Perc
from policy_details;

# policies according to staus
SELECT Status, COUNT(*) AS Policy_Count,
		ROUND(
			COUNT(*) * 100 / (SELECT COUNT(*) FROM policy_details) , 2) AS Policy_Percentage
FROM policy_details
GROUP BY Status;

# Max policy status 
SELECT Status, count(*) as policy_count 
from policy_details
group by Status order by policy_count desc limit 1;

#Active policy Status -- # "For every 2 inactive policies, there is approximately 1 active policy."
select 
round(sum(case when Status = 'Active' then 1 else 0 end) / 
	sum(case when Status != 'Active' then 1 else 0 end) ,2) as Active_ratio
from policy_details;

# Age Group wise highest number of policy
select c.`Age Group`, count(*) as Policy_Count
from customer_information c join policy_details p 
on p.`Customer ID` = c.`Customer ID`
group by c.`Age Group`;

# Top 3 age group by policy count 
select c.`Age Group`, count(*) as Policy_Count
from customer_information c join policy_details p 
on p.`Customer ID` = c.`Customer ID`
group by c.`Age Group` order by Policy_Count desc limit 3;

# Gender wise policy Participation
select Gender,count(*) as Policy_Count
from customer_information c join policy_details p 
on p.`Customer ID` = c.`Customer ID`
group by c.Gender;

# Max policy holder gender
select Gender,count(*) as Policy_Count
from customer_information c join policy_details p 
on p.`Customer ID` = c.`Customer ID`
group by c.Gender order by Policy_Count desc limit 1;

# difference between male and female policy counts 
select count(case when Gender = 'Male' then `Policy ID` else null end) -
	count(case when Gender = 'Female' then `Policy ID` else null end) as Policy_Difference
from customer_information c join policy_details p 
on p.`Customer ID` = c.`Customer ID`;

# Policy count in order of policy type
select `policy Type`, count(*) as Total_Policy 
from policy_details
group by `policy Type`;

# maximum number of policy 
select `policy Type`, count(*) as Total_Policy 
from policy_details
group by `policy Type` order by Total_Policy desc limit 1;

# minimum number of policy
# maximum number of policy 
select `policy Type`, count(*) as Total_Policy 
from policy_details
group by `policy Type` order by Total_Policy asc limit 1;

# premium growth rate over years
with cte as (
	select year(`Policy Start Date`) as years, sum(`Premium Amount`) as current_amount
    from policy_details
    group by year(`Policy Start Date`)),
cte2 as (
select years, current_amount,
lag(current_amount) over(order by years asc) as previous_amount
from cte)
select years,round( ((current_amount - previous_amount) / nullif(previous_amount, 0))* 100,2) as Growth_rate
from cte2;

# AVG premium growth rate over all years
with cte as (
	select year(`Policy Start Date`) as years, sum(`Premium Amount`) as current_amount
    from policy_details
    group by year(`Policy Start Date`)),
cte2 as (
select years, current_amount,
lag(current_amount) over(order by years asc) as previous_amount
from cte),
cte3 as (select years,round( ((current_amount - previous_amount) / nullif(previous_amount, 0))* 100,2) as Growth_rate
from cte2)
select avg(Growth_rate) as avg_Growth_rate from cte3;

 # difference between the highest and lowest premium growth rates.
with cte as (
	select year(`Policy Start Date`) as years, sum(`Premium Amount`) as current_amount
    from policy_details
    group by year(`Policy Start Date`)),
cte2 as (
select years, current_amount,
lag(current_amount) over(order by years asc) as previous_amount
from cte),
cte3 as (select years,round( ((current_amount - previous_amount) / nullif(previous_amount, 0))* 100,2) as Growth_rate
from cte2)
select round(max(Growth_rate) - min(Growth_rate) ,2) as highandlow_diff from cte3;

# yearly trend of policies ending from 2016 to 2034?
with cte as (
select year(`Policy End Date`) as years , count(*) as policy_count
from policy_details
group by year(`Policy End Date`) ),
cte2 as (
select years, policy_count, lag(policy_count) over(order by years asc) as previous_count
from cte)
select years,policy_count,
round(((policy_count - previous_count) / nullif(previous_count, 0)) * 100, 2) as trend
from cte2
where years between 2016 and 2034;

# Finding some insightes
# DA1. Which policy type has the highest total claim amount, and what percentage does it contribute to the overall claim amount
select `Policy Type`, sum(`Claim Amount`) as Claim_Amount,
round(sum(`Claim Amount`) / nullif((select sum(`Claim Amount`) from claims), 0), 2) * 100 as Claim_Percentage
from claims c join policy_details d 
on d.`Policy ID` = c.`Policy ID`
group by `Policy Type` order by Claim_Amount desc;

# DA2. Which policy type has the highest claim frequency (number of claims), and what percentage of total claims does it represent?
select `Policy Type`, count(`Claim ID`) as Claim_Count,
round(count(`Claim ID`) / nullif((select count(`Claim ID`) from claims), 0)  * 100, 2) as Claim_Percentage
from claims c join policy_details d 
on d.`Policy ID` = c.`Policy ID`
group by `Policy Type` order by Claim_Count desc;

# Which policy type has the highest average claim amount per claim?
select `Policy Type`, count(`Claim ID`) as Claim_Count, 
	round(sum(`Claim Amount`) / count(`Claim ID`) , 2) as avg_claim_amount
from claims c join policy_details d 
on d.`Policy ID` = c.`Policy ID`
group by `Policy Type` order by avg_claim_amount desc;

select distinct `Claim Status`
from claims;

# DA4. Which policy type has the highest claim denial rate, and what percentage of its claims are denied?
select p.`Policy Type`, 
round(sum(case when c.`Claim Status` = 'Denied' then 1 else 0 end) * 100 / count(c.`Claim ID`), 2) as denial_rate 
from policy_details p join claims c 
on c.`Policy ID` = p.`Policy ID`
group by p.`Policy Type` order by denial_rate desc;

# DA5. Which policy type has the highest claim approval rate, and what percentage of its claims are approved?
select p.`Policy Type`, 
round(sum(case when c.`Claim Status` = 'Approved' then 1 else 0 end) * 100 / count(c.`Claim ID`), 2) as approval_rate,
round(sum(case when c.`Claim Status` = 'Approved' then `Claim Amount` end) * 100 / sum(c.`Claim Amount`), 2) as cliam_percent
from policy_details p join claims c 
on c.`Policy ID` = p.`Policy ID`
group by p.`Policy Type` order by approval_rate desc;

# DA6. Which age group has the highest claim amount, and what percentage does it contribute to total claim amount?
select c.`Age Group`, sum(cl.`Claim Amount`) as total_claim,
round(sum(cl.`Claim Amount`) * 100  / (select sum(`Claim Amount`) from claims) , 2) as contribution
from customer_information c join policy_details p  
on c.`Customer ID` = p.`Customer ID` join claims cl
on p.`Policy ID` = cl.`Policy ID`
group by c.`Age Group` order by contribution desc;

# DA7. Which age group has the highest claim denial rate, and what percentage of claims are denied in that age group?
select c.`Age Group`, 
sum(case when cl.`Claim Status` = 'Denied' then 1 else 0 end) as total_denial_claim,
round(sum(case when cl.`Claim Status` = 'Denied' then 1 else 0 end) * 100 / count(cl.`Claim ID`),2) as denied_rate
from customer_information c join policy_details p  
on c.`Customer ID` = p.`Customer ID` join claims cl
on p.`Policy ID` = cl.`Policy ID`
group by c.`Age Group` order by total_denial_claim desc;

# DA8. Which age group has the highest average claim amount per claim?
SELECT
    c.`Age Group`,
    COUNT(cl.`Claim ID`) AS Claim_Count,
    ROUND(AVG(cl.`Claim Amount`), 2) AS Avg_Claim_Amount
FROM customer_information c
JOIN policy_details p
    ON c.`Customer ID` = p.`Customer ID`
JOIN claims cl
    ON p.`Policy ID` = cl.`Policy ID`
GROUP BY c.`Age Group`
ORDER BY Avg_Claim_Amount DESC;

# DA9. Which age group has the highest total premium amount, and what percentage does it contribute to the overall premium?
SELECT
    c.`Age Group`,
    SUM(p.`Premium Amount`) AS Total_Premium,
    ROUND(
        SUM(p.`Premium Amount`) * 100.0 /
        (SELECT SUM(`Premium Amount`) FROM policy_details),
        2
    ) AS Premium_Contribution
FROM customer_information c
JOIN policy_details p
    ON c.`Customer ID` = p.`Customer ID`
GROUP BY c.`Age Group`
ORDER BY Total_Premium DESC;

# DA10. Which policy type has the highest average premium amount per customer?
SELECT
    `Policy Type`,
    COUNT(DISTINCT `Customer ID`) AS Total_Customers,
    ROUND(
        SUM(`Premium Amount`) /
        COUNT(DISTINCT `Customer ID`),
        2
    ) AS Avg_Premium_Per_Customer
FROM policy_details
GROUP BY `Policy Type`
ORDER BY Avg_Premium_Per_Customer DESC;

# DA11. Which policy type has the highest average policy duration, and what is its average duration in years?
SELECT
    `Policy Type`,
    ROUND(
        AVG(DATEDIFF(`Policy End Date`, `Policy Start Date`) / 365.25),
        2
    ) AS Avg_Policy_Duration_Years
FROM policy_details
WHERE `Policy Start Date` IS NOT NULL
  AND `Policy End Date` IS NOT NULL
GROUP BY `Policy Type`
ORDER BY Avg_Policy_Duration_Years DESC;
