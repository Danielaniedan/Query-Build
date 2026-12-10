-- =====================================================================
-- SQL Case Study: Where should the store focus to grow revenue?
-- Database: Chinook (SQLite)  |  https://github.com/lerocha/chinook-database
--
-- Business question:
--   Is revenue driven by how MANY customers a market has, or by how
--   much each customer SPENDS? The answer decides whether growth should
--   come from acquiring customers or from raising spend per customer.
--
-- Sections: 1 baseline, 2 market table, 3 concentration, 4 spend per
-- customer, 5 trend, 6 what sells in the top markets.
-- =====================================================================


-- Q1. Baseline
-- Question: How big is the business and what does an average customer spend?
SELECT
    COUNT(*)                                        AS invoices,
    COUNT(DISTINCT CustomerId)                      AS customers,
    ROUND(SUM(Total), 2)                            AS revenue,
    ROUND(SUM(Total) / COUNT(DISTINCT CustomerId), 2) AS revenue_per_customer
FROM Invoice;


-- Q2. Market table
-- Question: For each country, how many customers, how much revenue, and
--           how much per customer?
-- Techniques: INNER JOIN, GROUP BY, aggregates, ORDER BY
SELECT
    c.Country,
    COUNT(DISTINCT c.CustomerId)                         AS customers,
    COUNT(i.InvoiceId)                                   AS invoices,
    ROUND(SUM(i.Total), 2)                               AS revenue,
    ROUND(SUM(i.Total) / COUNT(DISTINCT c.CustomerId), 2) AS revenue_per_customer
FROM Customer c
INNER JOIN Invoice i
    ON i.CustomerId = c.CustomerId
GROUP BY c.Country
ORDER BY revenue DESC;


-- Q3. Revenue concentration
-- Question: How much of revenue comes from the top few countries?
-- Techniques: CTE, window functions (SUM OVER, running total)
WITH country_revenue AS (
    SELECT c.Country, SUM(i.Total) AS revenue
    FROM Customer c
    INNER JOIN Invoice i
        ON i.CustomerId = c.CustomerId
    GROUP BY c.Country
)
SELECT
    Country,
    ROUND(revenue, 2)                                      AS revenue,
    ROUND(100.0 * revenue / SUM(revenue) OVER (), 1)       AS pct_of_total,
    ROUND(100.0 * SUM(revenue) OVER (
              ORDER BY revenue DESC
              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
          ) / SUM(revenue) OVER (), 1)                     AS cumulative_pct
FROM country_revenue
ORDER BY revenue DESC;


-- Q4. Spend per customer, reliable markets only
-- Question: Do any markets spend noticeably more per customer?
-- Techniques: INNER JOIN, GROUP BY + HAVING (ignore 1-customer markets,
--             where one buyer can distort the average)
SELECT
    c.Country,
    COUNT(DISTINCT c.CustomerId)                         AS customers,
    ROUND(SUM(i.Total) / COUNT(DISTINCT c.CustomerId), 2) AS revenue_per_customer
FROM Customer c
INNER JOIN Invoice i
    ON i.CustomerId = c.CustomerId
GROUP BY c.Country
HAVING COUNT(DISTINCT c.CustomerId) >= 2
ORDER BY revenue_per_customer DESC;


-- Q5. Is the business growing?
-- Question: How does revenue change year over year?
-- Techniques: CTE, LAG window function, CASE-free NULL handling
WITH yearly AS (
    SELECT strftime('%Y', InvoiceDate) AS sales_year,
           SUM(Total)                  AS revenue
    FROM Invoice
    GROUP BY sales_year
)
SELECT
    sales_year,
    ROUND(revenue, 2)                                   AS revenue,
    ROUND(revenue - LAG(revenue) OVER (ORDER BY sales_year), 2) AS change_vs_prior_year,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY sales_year))
          / LAG(revenue) OVER (ORDER BY sales_year), 1)  AS pct_change
FROM yearly
ORDER BY sales_year;


-- Q6. What sells in the top 3 markets?
-- Question: Which genres lead in each of the three biggest countries?
-- Techniques: subquery with LIMIT, CTE, ROW_NUMBER() PARTITION BY, 4-table JOIN
WITH top_countries AS (
    SELECT c.Country
    FROM Customer c
    INNER JOIN Invoice i ON i.CustomerId = c.CustomerId
    GROUP BY c.Country
    ORDER BY SUM(i.Total) DESC
    LIMIT 3
),
genre_sales AS (
    SELECT
        c.Country,
        g.Name AS genre,
        SUM(il.UnitPrice * il.Quantity) AS revenue
    FROM Customer c
    INNER JOIN Invoice i      ON i.CustomerId  = c.CustomerId
    INNER JOIN InvoiceLine il ON il.InvoiceId  = i.InvoiceId
    INNER JOIN Track t        ON t.TrackId     = il.TrackId
    INNER JOIN Genre g        ON g.GenreId     = t.GenreId
    WHERE c.Country IN (SELECT Country FROM top_countries)
    GROUP BY c.Country, g.GenreId, g.Name
),
ranked AS (
    SELECT
        Country, genre, ROUND(revenue, 2) AS revenue,
        ROW_NUMBER() OVER (PARTITION BY Country ORDER BY revenue DESC, genre) AS genre_rank
    FROM genre_sales
)
SELECT Country, genre_rank, genre, revenue
FROM ranked
WHERE genre_rank <= 3
ORDER BY Country, genre_rank;
