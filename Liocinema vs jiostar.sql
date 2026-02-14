
--Total Users

SELECT 'Liocinema' AS Platform, COUNT(user_id) AS total_users
FROM liocinema_db.dbo.subscribers

UNION ALL

SELECT 'Jiostar' AS Platform, COUNT(user_id) AS total_users
FROM jiotstar_db.[dbo].[subscribers]




SELECT 'Liocinema' AS platform, MONTH(subscription_date) AS month_no,
DATENAME(MONTH, subscription_date) AS month_name,
COUNT(user_id) AS total_users
FROM liocinema_db.dbo.subscribers
GROUP BY  MONTH(subscription_date), DATENAME(MONTH, subscription_date)

UNION ALL

 SELECT 'Jiostar' AS platform,
MONTH(subscription_date) AS month_no,
DATENAME(MONTH, subscription_date) AS month_name,
COUNT(user_id) AS total_users
FROM jiotstar_db.dbo.subscribers
GROUP BY MONTH(subscription_date),
DATENAME(MONTH, subscription_date)
ORDER BY month_no

--Content Library Comparison
SELECT 'LioCinema' AS Platform,
COUNT (content_id) AS Total_Content
FROM liocinema_db.dbo.contents

UNION ALL

SELECT 'Jiostar' AS Platform,
COUNT(content_id) AS Total_Content
FROM jiotstar_db.dbo.contents




SELECT platform,content_type,language,genre, total_contents
FROM (
 SELECT 
'Liocinema' AS platform,content_type,language,
 genre, COUNT(content_id) AS total_contents
 FROM liocinema_db.dbo.contents
 GROUP BY content_type, language, genre

 UNION ALL

 SELECT 'Jiostar' AS platform,content_type,
language,genre,COUNT(content_id) AS total_contents
FROM jiotstar_db.dbo.contents
GROUP BY content_type, language, genre
) t
ORDER BY platform, genre;

--User Demographics

SELECT 'Liocinema' AS Platform, COUNT(user_id) AS total_users,age_group,city_tier,subscription_plan
FROM liocinema_db.dbo.subscribers
GROUP BY age_group,city_tier,subscription_plan

UNION ALL

SELECT 'Jiostar' AS Platform, COUNT(user_id) AS total_users,age_group,city_tier,subscription_plan
FROM jiotstar_db.[dbo].[subscribers]
GROUP BY age_group,city_tier,subscription_plan

--Active vs Inactive Users
SELECT 'LioCinema' AS Platform, age_group,subscription_plan,COUNT(*) AS total_users,
SUM(CASE WHEN last_active_date IS NULL THEN 1 ELSE 0 END) AS active_users,
SUM(CASE WHEN last_active_date IS NOT NULL THEN 1 ELSE 0 END) AS inactive_users,
SUM(CASE WHEN last_active_date IS NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS active_pct,
SUM(CASE WHEN last_active_date IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS inactive_pct
FROM liocinema_db.dbo.subscribers
GROUP BY age_group, subscription_plan

UNION ALL

SELECT 'Jioatar' AS Platform, age_group,subscription_plan,COUNT(*) AS total_users,
SUM(CASE WHEN last_active_date IS NULL THEN 1 ELSE 0 END) AS active_users,
SUM(CASE WHEN last_active_date IS NOT NULL THEN 1 ELSE 0 END) AS inactive_users,
SUM(CASE WHEN last_active_date IS NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS active_pct,
SUM(CASE WHEN last_active_date IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS inactive_pct
FROM jiotstar_db.dbo.subscribers
GROUP BY  age_group, subscription_plan;


--Watch Time Analysis

SELECT 'Liocinema' AS platform, cc.device_type , s.city_tier, AVG(cc.total_watch_time_mins) avg_watch_time
FROM liocinema_db.[dbo].[subscribers] s JOIN  liocinema_db.[dbo].[content_consumption] cc
ON s.user_id =cc.user_id
GROUP BY cc.device_type , s.city_tier

UNION ALL

SELECT 'Jiostar' AS platform, cc.device_type , s.city_tier, AVG(cc.total_watch_time_mins) avg_watch_time
FROM 
jiotstar_db.[dbo].[subscribers] s JOIN  
jiotstar_db.[dbo].[content_consumption] cc
ON s.user_id =cc.user_id
GROUP BY cc.device_type , s.city_tier 



--Downgrade Trends 

 SELECT 'Liocinema' AS platform, DATENAME(MONTH,plan_change_date),
SUM ( CASE WHEN subscription_plan IS NOT NULL
AND new_subscription_plan IS NOT NULL AND subscription_plan ='Premium'AND new_subscription_plan IN ('Basic','Free') THEN 1 ELSE 0 END) AS downgrade
FROM liocinema_db.[dbo].[subscribers]
GROUP BY  DATENAME(MONTH,plan_change_date)

UNION ALL

SELECT 'Jiostar' AS platform, DATENAME(MONTH,plan_change_date)
,SUM( CASE WHEN subscription_plan IS NOT NULL
AND new_subscription_plan IS NOT NULL AND subscription_plan ='Premium'AND new_subscription_plan IN ('VIP','Free') THEN 1 ELSE 0 END) AS downgrade

FROM jiotstar_db.[dbo].[subscribers]
GROUP BY  DATENAME(MONTH,plan_change_date) 

--Upgrade Patterns

SELECT'Liocinema' AS platform, DATENAME(MONTH,plan_change_date),
SUM ( CASE WHEN subscription_plan IS NOT NULL
AND new_subscription_plan IS NOT NULL AND 
   subscription_plan = 'Free'
       AND new_subscription_plan IN ('Basic','Premium')
  THEN 1

  WHEN subscription_plan = 'Basic'
       AND new_subscription_plan = 'Premium'
  THEN 1

  ELSE 0
END ) AS Upgrade


FROM liocinema_db.[dbo].[subscribers]
WHERE plan_change_date IS NOT NULL
GROUP BY  DATENAME(MONTH,plan_change_date)

UNION ALL

SELECT 'Jiostar' AS platform, DATENAME(MONTH,plan_change_date),
SUM ( CASE WHEN subscription_plan IS NOT NULL AND new_subscription_plan IS NOT NULL AND 
   subscription_plan = 'Free'
       AND new_subscription_plan IN ('VIP','Premium')
  THEN 1

  WHEN subscription_plan = 'VIP'
       AND new_subscription_plan = 'Premim'
  THEN 1

  ELSE 0
END ) AS Upgrade

FROM jiotstar_db.[dbo].[subscribers]
WHERE plan_change_date IS NOT NULL
GROUP BY  DATENAME(MONTH,plan_change_date)

--Paid Users Distribution

SELECT 
    'Liocinema' AS platform,
    city_tier,
    COUNT(user_id) AS total_users,
    SUM(CASE WHEN subscription_plan IN ('Basic','Premium') THEN 1 ELSE 0 END) AS paid_users,
    SUM(CASE WHEN subscription_plan IN ('Basic','Premium') THEN 1 ELSE 0 END) * 100.0 / COUNT(user_id) AS paid_users_pct
FROM liocinema_db.dbo.subscribers
GROUP BY city_tier

UNION ALL

SELECT 
    'Jiostar' AS platform,
    city_tier,
    COUNT(user_id) AS total_users,
    SUM(CASE WHEN subscription_plan IN ('VIP','Premium') THEN 1 ELSE 0 END) AS paid_users,
    SUM(CASE WHEN subscription_plan IN ('VIP','Premium') THEN 1 ELSE 0 END) * 100.0 / COUNT(user_id) AS paid_users_pct
FROM jiotstar_db.dbo.subscribers
GROUP BY city_tier;

SELECT 'Liocinema' AS platform,
SUM(CASE WHEN subscription_plan = 'Basic' THEN 69
WHEN subscription_plan = 'Premium' THEN 129  ELSE 0 END
        *
DATEDIFF( MONTH,subscription_date,ISNULL(plan_change_date, '2024-11-30')))
    +
SUM( CASE  WHEN new_subscription_plan = 'Basic' THEN 69 
WHEN new_subscription_plan = 'Premium' THEN 12 ELSE 0 END
        *
DATEDIFF(MONTH, plan_change_date,ISNULL(last_active_date, '2024-11-30'))) AS total_revenue
FROM liocinema_db.dbo.subscribers

UNION ALL

SELECT 'Jiostar' AS platform,
 SUM(CASE WHEN subscription_plan = 'VIP' THEN 159
 WHEN subscription_plan = 'Premium' THEN 359  ELSE 0 END
        *
 DATEDIFF(MONTH,subscription_date,ISNULL(plan_change_date, '2024-11-30')))
    +
SUM(CASE WHEN new_subscription_plan = 'VIP' THEN 159 WHEN new_subscription_plan = 'Premium' THEN 359 ELSE 0 END
        *
 DATEDIFF(MONTH,plan_change_date, ISNULL(last_active_date, '2024-11-30'))) AS total_revenue
 FROM jiotstar_db.dbo.subscribers


CREATE VIEW vw_subscribers_all AS
SELECT 'LioCinema' AS platform,user_id,
age_group,city_tier,
subscription_date,subscription_plan,
last_active_date,plan_change_date,new_subscription_plan
FROM liocinema_db.dbo.subscribers
UNION ALL

SELECT 'Jiostar' AS platform,user_id,
age_group,city_tier,
subscription_date,subscription_plan,
last_active_date,plan_change_date,
new_subscription_plan
FROM jiotstar_db.dbo.subscribers;

CREATE VIEW vw_content_all AS
SELECT 'LioCinema' AS platform,content_id,
content_type,language,
genre,run_time
FROM liocinema_db.dbo.contents

UNION ALL

SELECT 'Jiostar' AS platform,content_id,
content_type,language,
genre, run_time
FROM jiotstar_db.dbo.contents;


CREATE VIEW vw_consumption_all AS
SELECT 'LioCinema' AS platform,user_id,
device_type,total_watch_time_mins
FROM liocinema_db.dbo.content_consumption

UNION ALL

SELECT 'Jiostar' AS platform,user_id,
device_type,total_watch_time_mins
FROM jiotstar_db.dbo.content_consumption;


CREATE VIEW vw_active_inactive_users AS
SELECT platform,age_group,
 city_tier,subscription_plan,
 COUNT(*) AS total_users,
 SUM(CASE WHEN last_active_date IS NULL THEN 1 ELSE 0 END) AS active_users,
 SUM(CASE WHEN last_active_date IS NOT NULL THEN 1 ELSE 0 END) AS inactive_users
FROM vw_subscribers_all
GROUP BY platform, age_group, city_tier, subscription_plan;


CREATE VIEW vw_monthly_user_growth AS
SELECT  platform,YEAR(subscription_date) AS year,MONTH(subscription_date) AS month_no,
DATENAME(MONTH, subscription_date) AS month_name,
COUNT(*) AS total_users
FROM vw_subscribers_all
GROUP BY 
platform, 
YEAR(subscription_date), MONTH(subscription_date), 
DATENAME(MONTH, subscription_date);


CREATE VIEW vw_plan_change_trends AS
SELECT platform,
YEAR(plan_change_date) AS year,MONTH(plan_change_date) AS month_no,
DATENAME(MONTH, plan_change_date) AS month_name,
SUM(CASE WHEN subscription_plan = 'Free' AND new_subscription_plan IN ('Basic','Premium') THEN 1
WHEN subscription_plan = 'Basic' AND new_subscription_plan = 'Premium' THEN 1
WHEN subscription_plan = 'Free' AND new_subscription_plan IN ('VIP','Premium') THEN 1
ELSE 0 END) AS upgrade_users,

SUM(CASE 
 WHEN subscription_plan = 'Premium' AND new_subscription_plan IN ('Basic','Free') THEN 1
 WHEN subscription_plan = 'VIP' AND new_subscription_plan = 'Free' THEN 1
 ELSE 0 END) AS downgrade_users

FROM vw_subscribers_all
WHERE plan_change_date IS NOT NULL
GROUP BY platform, 
YEAR(plan_change_date), 
MONTH(plan_change_date), 
DATENAME(MONTH, plan_change_date);


CREATE VIEW vw_paid_users_by_city AS
SELECT platform,city_tier,
COUNT(*) AS total_users,
SUM(CASE WHEN subscription_plan IN ('Basic','VIP','Premium') THEN 1 ELSE 0 END) AS paid_users
FROM vw_subscribers_all
GROUP BY platform, city_tier;





CREATE VIEW vw_monthly_revenue AS
SELECT  platform,YEAR(subscription_date) AS year,
MONTH(subscription_date) AS month_no, DATENAME(MONTH, subscription_date) AS month_name,
SUM(CASE WHEN subscription_plan = 'Basic' THEN 199
 WHEN subscription_plan = 'VIP' THEN 199
 WHEN subscription_plan = 'Premium' THEN 499
 ELSE 0nEND
    ) AS revenue

FROM vw_subscribers_all
GROUP BY  platform, YEAR(subscription_date), 
MONTH(subscription_date), 
DATENAME(MONTH, subscription_date);



























SELECT * FROM [dbo].[content_consumption]
SELECT * FROM [dbo].[contents]




