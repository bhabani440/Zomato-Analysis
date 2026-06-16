CREATE DATABASE zomato;
USE zomato;
SELECT *
FROM main21;
Select count("restraunt name") from main21;

Show tables;
ALTER TABLE country
RENAME COLUMN `ï»¿Country ID` TO CountryID;

ALTER TABLE main21
ADD COLUMN Opening_Date DATE;
Desc main21;
-- Disable safe updates
SET SQL_SAFE_UPDATES = 0;

-- Convert Date of Opening into proper DATE format
UPDATE main21
SET Opening_Date = STR_TO_DATE(
    REPLACE(`Date of Opening`, '_', '-'),
    '%Y-%m-%d'
);
-- Verify output
SELECT
    `Date of Opening`,
    Opening_Date
FROM main21
LIMIT 10;

-- 1. Build a country Map Table
CREATE TABLE country_map (
    CountryCode INT,
    Country VARCHAR(100)
);
INSERT INTO country_map VALUES
(1,'India'),
(14,'Australia'),
(30,'Brazil'),
(37,'Canada'),
(94,'Indonesia'),
(148,'New Zealand'),
(162,'Phillipines'),
(166,'Qatar'),
(184,'Singapore'),
(189,'South Africa'),
(191,'Sri Lanka'),
(208,'Turkey'),
(214,'UAE'),
(215,'United Kingdom'),
(216,'United States');

SELECT * FROM country_map;

SELECT
    c.Country,
    COUNT(m.RestaurantID) AS Total_Restaurants
FROM main21 m
LEFT JOIN country c
ON m.CountryCode = c.CountryID
GROUP BY c.Country;

-- 2.Build a Calendar Table using the Column Datekey
CREATE TABLE calendar_table AS
SELECT
    Opening_Date,
    YEAR(Opening_Date) AS Year,
    MONTH(Opening_Date) AS MonthNo,
    MONTHNAME(Opening_Date) AS MonthFullName,
    CONCAT('Q', QUARTER(Opening_Date)) AS QuarterNo,
    DATE_FORMAT(Opening_Date,'%Y-%b') AS YearMonth,
    WEEKDAY(Opening_Date) + 1 AS WeekDayNo,
    DAYNAME(Opening_Date) AS WeekDayName,
    CASE
        WHEN MONTH(Opening_Date) >= 4
        THEN MONTH(Opening_Date) - 3
        ELSE MONTH(Opening_Date) + 9
    END AS FinancialMonth,
    CASE
        WHEN MONTH(Opening_Date) BETWEEN 4 AND 6 THEN 'Q1'
        WHEN MONTH(Opening_Date) BETWEEN 7 AND 9 THEN 'Q2'
        WHEN MONTH(Opening_Date) BETWEEN 10 AND 12 THEN 'Q3'
        ELSE 'Q4'
    END AS FinancialQuarter FROM main21;
	SELECT * FROM calendar_table;

-- 3. Find Number of Restaurants based on City and Country
SELECT
    c.Country,
    m.City,
    COUNT(m.RestaurantID) AS Total_Restaurants
FROM main21 m
JOIN country_map c
ON m.CountryCode = c.CountryCode
GROUP BY c.Country, m.City
ORDER BY Total_Restaurants DESC;

-- 4. Restaurants Opening based on Year, Quarter, Month
-- by year
SELECT
    cal.Year,
    COUNT(m.RestaurantID) AS Restaurants_Opened
FROM main21 m
JOIN calendar_table cal
ON m.Opening_Date = cal.Opening_Date
GROUP BY cal.Year
ORDER BY cal.Year;

-- by Quarter
SELECT
    cal.QuarterNo,
    COUNT(m.RestaurantID) AS Restaurants_Opened
FROM main21 m
JOIN calendar_table cal
ON m.Opening_Date = cal.Opening_Date
GROUP BY cal.QuarterNo
ORDER BY cal.QuarterNo;

-- By Month
SELECT
    cal.MonthFullName,
    COUNT(m.RestaurantID) AS Restaurants_Opened
FROM main21 m
JOIN calendar_table cal
ON m.Opening_Date = cal.Opening_Date
GROUP BY cal.MonthFullName
ORDER BY Restaurants_Opened DESC;

-- 5. Count of Restaurants based on Average Ratings
-- Rating Bucket Analysis
SELECT
    CASE
        WHEN Rating < 2 THEN 'Very Poor'
        WHEN Rating < 3 THEN 'Poor'
        WHEN Rating < 3.5 THEN 'Average'
        WHEN Rating < 4 THEN 'Good'
        WHEN Rating < 4.5 THEN 'Very Good'
        ELSE 'Excellent'
        END AS Rating_Bucket,
COUNT(*) AS Total_Restaurants
FROM main21
GROUP BY Rating_Bucket
ORDER BY Total_Restaurants DESC;

-- 6. Create Buckets based on Average Price
SELECT
CASE
WHEN Price_range = 1 THEN 'Budget'
WHEN Price_range = 2 THEN 'Affordable'
WHEN Price_range = 3 THEN 'Expensive'
WHEN Price_range = 4 THEN 'Luxury'
ELSE 'Unknown'
END AS Price_Bucket,
COUNT(*) AS Total_Restaurants
FROM main21
GROUP BY Price_Bucket
ORDER BY Total_Restaurants DESC;

-- 7. Percentage of Restaurants based on Has_Table_booking
SELECT Has_Table_booking, COUNT(*) AS Total_Restaurants,
ROUND(COUNT(*) * 100.0 /(SELECT COUNT(*) FROM main21),2) AS Percentage FROM main21 GROUP BY Has_Table_booking;

-- 8. Percentage of Restaurants based on Has_Online_delivery
SELECT Has_Online_delivery, COUNT(*) AS Total_Restaurants,
ROUND(COUNT(*) * 100.0 /(SELECT COUNT(*) FROM main21),2) AS Percentage FROM main21 GROUP BY Has_Online_delivery;

-- Top 10 Cities by Restaurants
SELECT City, COUNT(*) AS Total_Restaurants FROM main21 GROUP BY City ORDER BY Total_Restaurants DESC LIMIT 10;

-- Top 10 Cuisines
SELECT Cuisines,
COUNT(*) AS Total_Restaurants
FROM main21 GROUP BY Cuisines ORDER BY Total_Restaurants DESC LIMIT 10;

-- Top Rated Restaurants
SELECT `Restaurant Name`, City, Rating FROM main21 ORDER BY Rating DESC LIMIT 10;

-- Most Voted Restaurants
SELECT `Restaurant Name`,Votesm FROM main21 ORDER BY Votes DESC LIMIT 10;

-- Average Rating by Country
SELECT c.Country, ROUND(AVG(m.Rating),2) AS Avg_Rating FROM main21 m JOIN country_map c ON m.CountryCode = c.CountryCode GROUP BY c.Country ORDER BY Avg_Rating DESC;