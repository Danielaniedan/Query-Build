# Query-Build
Business question Insight Summary
# Insight Summary: Where Should the Store Focus to Grow Revenue?

**Question:** Is revenue driven by how many customers a market has, or by how much each customer spends?
**Data:** Chinook digital music store (59 customers, 412 invoices, about $2,328.60 in revenue). Queries are in `market_priority_queries.sql`.

## Answer

**Revenue follows customer count, not spend per customer.** Customers spend almost the same amount everywhere, so the biggest markets are simply the ones with the most customers.

## Evidence

| Country | Customers | Revenue | Revenue per customer |
|---|---|---|---|
| USA | 13 | $523.06 | $40.24 |
| Canada | 8 | $303.96 | $38.00 |
| France | 5 | $195.10 | $39.02 |
| Brazil | 5 | $190.10 | $38.02 |
| Germany | 4 | $156.48 | $39.12 |

- **Spend per customer is flat.** The five biggest markets sit within about $2.25 of each other ($38.00 to $40.24), so the USA leads by headcount, not by spending more.
- **Revenue is concentrated.** The top 3 countries (USA, Canada, France) bring in about 44% of revenue, and the top 5 about 59%.
- **A few small markets look higher-spending but are not reliable.** Chile ($46.62, 1 customer) and the Czech Republic ($45.12, 2 customers) rest on too few buyers to draw conclusions.
- **The business is not growing.** Yearly revenue stays in a narrow band of roughly $450 to $481 across the five years, with no upward trend.
- **Rock is the top genre overall** (about $827, roughly a third of revenue).

## Recommendations

1. **Grow by acquiring customers.** Since spend per customer barely varies, more customers is the lever, not pricing or upselling in existing markets.
2. **Pilot before committing.** Test one or two new markets with a small campaign and measure acquisition cost, because this data can't say which market is cheapest to enter.
3. **Don't chase "high spenders".** Per-customer differences here are too small and too thinly sampled to base a strategy on.

## Lagos benchmark

Customers here spend about $39 in total across the five years of data, roughly **$8 per customer per year**. If a Lagos launch behaves like these markets, expect revenue to scale with the number of customers won rather than with a higher spend per head. Local pricing and demand should be tested early, since Chinook is sample data.

## Limitations

- Chinook is a small, fictional dataset, so these patterns illustrate a method, not real Lagos demand.
- The data has no customer acquisition cost, so it can't say which market is cheapest to grow.
- Markets with 1 to 3 customers have unreliable averages.



