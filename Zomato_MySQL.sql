create database zomatodb;
use zomatodb;

create table countrycode(Countrycode INT primary KEY,
Country varchar(100));

CREATE TABLE zomatorest (RestaurantID INT PRIMARY KEY,
    RestaurantName VARCHAR(255),
    CountryCode INT,
    City VARCHAR(100),
    Address TEXT,
    Locality VARCHAR(255),
    LocalityVerbose TEXT,
    Longitude DECIMAL(10, 6),
    Latitude DECIMAL(10, 6),
    Cuisines TEXT,
    Currency VARCHAR(50),
    Has_Table_booking VARCHAR(10),
    Has_Online_delivery VARCHAR(10),
    Is_delivering_now VARCHAR(10),
    Switch_to_order_menu VARCHAR(10),
    Price_range INT,
    Votes INT,
    Average_Cost_for_two INT,
    Aggregate_rating DECIMAL(3, 1),
    Rating_color VARCHAR(50),
    Rating_text VARCHAR(50),
    Datekey_Opening DATE DEFAULT NULL
);

SET GLOBAL local_infile = 1;


LOAD DATA LOCAL infile 'path/to/Country-Code.csv'
into table countrycode
FIELDS terminated by ','
enclosed by '"'
lines terminated by '\r\n'
ignore 1 lines;

LOAD DATA LOCAL infile 'path/to/Zomato Restaurant Data.csv'
into table zomatorest
FIELDS terminated by ','
enclosed by '"'
lines terminated by '\r\n'
ignore 1 lines
(
    RestaurantID,
    RestaurantName,
    CountryCode,
    City,
    Address,
    Locality,
    LocalityVerbose,
    Longitude,
    Latitude,
    Cuisines,
    Currency,
    Has_Table_booking,
    Has_Online_delivery,
    Is_delivering_now,
    Switch_to_order_menu,
    Price_range,
    Votes,
    Average_Cost_for_two,
    Aggregate_rating,
    Datekey_Opening,
    @dummy_rating_color,  -- handles rating color if present in raw rating text
    @dummy_rating_text,   -- handles text description
    @dummy_Date           -- handles date column if blank/formatted in CSV
);

CREATE VIEW zomatodb.view_restaurant_analytics AS
SELECT 
     r.RestaurantID,
     r.RestaurantName,
     c.Country,
     c.Countrycode,
     r.City,
     r.Address,
     r.Locality,
     r.Longitude,
     r.Latitude,
     r.Cuisines,
     r.Currency,
     r.Average_Cost_for_two,
     r.Aggregate_rating AS Rating,
     r.Has_Table_booking,
     r.Has_online_delivery,
     r. Datekey_Opening ,
     CASE
        WHEN r.Average_Cost_for_two <= 500 THEN 'Budget (0-500)'
		WHEN r.Average_Cost_for_two BETWEEN 501 AND 1000 THEN 'Mid-Range(501-1000)'
		WHEN r.Average_Cost_for_two BETWEEN 1001 AND 2000 THEN 'Expensive(1001-2000)'
        Else'Luxury(>2000)'
	END AS Price_Bucket
FROM zomatodb.zomatorest r
LEFT JOIN zomatodb.countrycode c
	ON r.CountryCode = c.Countrycode;

CREATE VIEW zomatodb.view_calender_table AS
SELECT distinct
	Datekey_Opening     AS Datekey,
    YEAR(Datekey_Opening ) AS Year,
    MONTH(Datekey_Opening ) AS Monthno,
    MONTHNAME(Datekey_Opening ) AS Monthfullname,
    CONCAT('Q',QUARTER(Datekey_Opening )) AS Quarter,
    date_format(Datekey_Opening ,'%Y-%b') AS YearMonth,
    weekday(Datekey_Opening ) +1 AS Weekdayno,
    dayname(Datekey_Opening ) AS Weekdayname,
    CASE
	    WHEN MONTH(Datekey_Opening ) >=4 THEN MONTH(Datekey_Opening)-3
		ELSE MONTH(Datekey_Opening ) + 9
    END AS FinancialMonth,
	CASE
	   WHEN MONTH(Datekey_Opening ) BETWEEN 4 AND 6 THEN 'FQ1'
       WHEN MONTH(Datekey_Opening ) BETWEEN 7 AND 9 THEN 'FQ2'
       WHEN MONTH(Datekey_Opening ) BETWEEN 10 AND 12 THEN 'FQ3'
       ELSE 'FQ4'
	END AS FinancialQuarter
FROM zomatodb.zomatorest
WHERE Datekey_Opening  IS NOT NULL;


-- KPI 1
SELECT
    RestaurantID,
    RestaurantName,
    Country,
    City,
    Latitude,
    Longitude
FROM zomatodb.view_restaurant_analytics;
       
-- KPI 2
SELECT * FROM zomatodb.view_calender_table
order by Datekey ASC;

-- KPI 3 RESTAURANT BY CITY AND COUNTRY
SELECT 
    Country,
    City,
    COUNT(RestaurantID) AS Total_Restaurants
    FROM zomatodb.view_restaurant_analytics
    group by Country,City
    ORDER BY Total_Restaurants DESC;

-- TOTAL RESTAURANTS    
SELECT
count(RestaurantID) AS Total_Restaurants
FROM zomatodb.view_restaurant_analytics;

-- KPI4 Opening by year,Quarter,Month
SELECT
cal.year,cal.Quarter,cal.Monthfullname,
COUNT(r.RestaurantID) AS Total_Opened
FROM zomatodb.view_restaurant_analytics r
JOIN zomatodb.view_calender_table cal 
    ON r.Datekey_Opening = cal.Datekey
GROUP BY cal.Year,cal.Quarter,cal.Monthno,cal.Monthfullname
ORDER BY cal.Year ASC, cal.Monthno ASC;

-- KPI 5 Restaurant by rating
SELECT
Rating,
COUNT(RestaurantID) AS Total_Restaurants
FROM zomatodb.view_restaurant_analytics
group by Rating
ORDER BY Rating DESC;

-- KPI 6 Restaurant by pricr bucket
SELECT
Price_Bucket,
count(RestaurantID) AS Total_Restaurants
FROM zomatodb.view_restaurant_analytics
group by Price_Bucket
ORDER BY Total_Restaurants DESC;

-- KPI 7 Table Booking%
SELECT
    Has_Table_booking,
	COUNT(RestaurantID) AS Total,
	ROUND((COUNT(RestaurantID)*100.0)/(SELECT COUNT(*)
        FROM zomatodb.view_restaurant_analytics), 2) AS Percentage
FROM zomatodb.view_restaurant_analytics 
GROUP BY Has_Table_booking;

-- KPI 8 Online Delivery %
SELECT
    Has_Online_delivery,
    COUNT(RestaurantID) AS Total,
    ROUND((COUNT(RestaurantID)*100.0)/(select count(*)
    FROM zomatodb.view_restaurant_analytics),2) AS Percentage
    FROM zomatodb.view_restaurant_analytics
    group by Has_Online_delivery;
    
-- KPI 9 Cuisines,City and Rating Breakdown
SELECT
    Country,
    City,
    Cuisines,
    ROUND(AVG(Rating),2) AS Avg_Rating,
    count(RestaurantID) AS Total
    FROM zomatodb.view_restaurant_analytics
    group by Country,City,Cuisines
    ORDER BY Total DESC;
    
    SELECT * FROM zomatodb.view_restaurant_analytics;
    SELECT * FROM zomatodb.view_calender_table;
    
    
    
