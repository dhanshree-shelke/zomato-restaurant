# Zomato Restaurant Analytics

## Project Overview
Analysis of Zomato restaurant data across countries and cities to understand restaurant distribution, ratings, pricing, and service options (table booking, online delivery). Built with MySQL, Power BI, Tableau and Excel.

## Dashboard Screenshots

### Power BI
![Power BI Dashboard](PowerBI_Dashboard.png)

### Tableau
![Tableau Dashboard](Tableau_Dashboard.png)

## Objectives
- Build a country map table and a calendar table (with financial month and quarter)
- Analyse restaurant counts by country and city
- Track restaurant openings by year, quarter and month
- Analyse rating distribution and price buckets
- Measure table booking % and online delivery %
- Analyse cuisines by city and rating

## Tools & Technologies
| Tool | Usage |
|------|-------|
| MySQL | Database, views, KPI queries |
| Power BI | Interactive dashboard |
| Tableau | Visual analysis |
| Excel | Data preparation and analysis |

## Dataset
- `Zomato Restaurant Data.xlsx` - restaurant details (location, cuisines, cost for two, rating, votes, table booking / online delivery flags, opening date)
- `Country-Code.xlsx` - country code to country name mapping

## Files in this Repository
| File | Description |
|---|---|
| `Zomato Restaurant Data.xlsx` | Raw restaurant dataset |
| `Country-Code.xlsx` | Country code to country name mapping |
| `Zomato Questionnaires.txt` | Project questions / KPI list |
| `Zomato_MySQL.sql` | MySQL schema, views and KPI queries |
| `Zomato_PowerBI.pbix` | Power BI dashboard |
| `Zomato_Tableau.twbx` | Tableau workbook |
| `Zomato_Excel.xlsx` | Excel analysis |

## SQL Work
- Created tables `countrycode` and `zomatorest`
- Created views `view_restaurant_analytics` (includes price bucket) and `view_calender_table` (Year, Quarter, Month, Weekday, Financial Month / Quarter)
- Wrote queries for all 9 KPIs

### Price buckets (average cost for two)
| Bucket | Range |
|---|---|
| Budget | 0 - 500 |
| Mid-Range | 501 - 1000 |
| Expensive | 1001 - 2000 |
| Luxury | > 2000 |

## KPIs Covered
1. Restaurant locations map
2. Calendar table
3. Restaurants by city and country
4. Openings by year, quarter and month
5. Restaurants by rating
6. Restaurants by price bucket
7. Table booking %
8. Online delivery %
9. Cuisine, city and rating breakdown

## How to Run
1. Save the two Excel data files as CSV.
2. In `Zomato_MySQL.sql`, replace `path/to/...` in the `LOAD DATA` statements with your CSV locations, then run the script in MySQL.
3. Open `Zomato_PowerBI.pbix` in Power BI Desktop and `Zomato_Tableau.twbx` in Tableau.
