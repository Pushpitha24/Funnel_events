use funnel_events;
select * from funnel_events;

#Count Unique Users at Each Stage
SELECT step, COUNT(DISTINCT user_id) AS users FROM funnel_events GROUP BY step;

#Display Stages in Correct Order
SELECT step, COUNT(DISTINCT user_id) AS users FROM funnel_events GROUP BY step ORDER BY
CASE
    WHEN step = 'visited_site' THEN 1
    WHEN step = 'signup_started' THEN 2
    WHEN step = 'details_filled' THEN 3
    WHEN step = 'email_verified' THEN 4
    WHEN step = 'purchase_completed' THEN 5
END;

# store the result
CREATE TEMPORARY TABLE funnel AS SELECT step, COUNT(DISTINCT user_id) AS users FROM funnel_events GROUP BY step;
SELECT * FROM funnel;

# Previous Stage Users
SELECT step, users, LAG(users) OVER (ORDER BY
        CASE
            WHEN step = 'visited_site' THEN 1
            WHEN step = 'signup_started' THEN 2
            WHEN step = 'details_filled' THEN 3
            WHEN step = 'email_verified' THEN 4
            WHEN step = 'purchase_completed' THEN 5
        END
    ) AS previous_users FROM funnel;
    
# Calculate Conversion Rate
SELECT step, users, LAG(users) OVER(ORDER BY
        CASE
            WHEN step='visited_site' THEN 1
            WHEN step='signup_started' THEN 2
            WHEN step='details_filled' THEN 3
            WHEN step='email_verified' THEN 4
            WHEN step='purchase_completed' THEN 5
        END ) AS previous_users,
    ROUND(users * 100.0 / LAG(users) OVER(ORDER BY
            CASE
                WHEN step='visited_site' THEN 1
                WHEN step='signup_started' THEN 2
                WHEN step='details_filled' THEN 3
                WHEN step='email_verified' THEN 4
                WHEN step='purchase_completed' THEN 5
            END),2) AS conversion_rate FROM funnel;
            
# Calculate Drop-off

SELECT step, users, LAG(users) OVER (ORDER BY 
CASE WHEN step='visited_site' THEN 1 WHEN step='signup_started' THEN 2 
WHEN step='details_filled' THEN 3 WHEN step='email_verified' THEN 4 
WHEN step='purchase_completed' THEN 5 END) AS previous_users,
ROUND(users * 100.0 /
LAG(users) OVER (ORDER BY 
CASE WHEN step='visited_site' THEN 1 WHEN step='signup_started' THEN 2 WHEN step='details_filled' THEN 3 
WHEN step='email_verified' THEN 4 WHEN step='purchase_completed' THEN 5 END), 2) AS conversion_rate,
LAG(users) OVER (ORDER BY 
CASE WHEN step='visited_site' THEN 1 WHEN step='signup_started' THEN 2 WHEN step='details_filled' THEN 3 
WHEN step='email_verified' THEN 4 WHEN step='purchase_completed' THEN 5 END) - users AS drop_off
FROM funnel;

/* Insights: The biggest drop-off occurs between Signup Started and Details Filled, 
where 54 users leave the funnel (64% conversion).

Recommendation: Simplify the signup form and improve the user experience to reduce drop-offs and 
increase overall conversions.*/
