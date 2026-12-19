# England and Wales Housing Affordability by Region, 1997-2025

An analysis of how house prices have moved relative to earnings across
England and Wales, using ONS data, SQL and Power BI.

## The question

Since 2015, has house price growth outpaced earnings growth, and which
regions have become the least affordable?

The main measure is the house price to earnings ratio: median house price
divided by median workplace-based annual earnings. A ratio of 8 means a
typical home costs 8 times a typical annual salary.

## Data

- **Source:** Office for National Statistics (ONS), "Housing affordability
  in England and Wales: 2025" dataset.
- **Tables used:** 1a (median house price), 1b (median earnings) and
  1c (median affordability ratio), by region.
- **Coverage:** 9 English regions plus Wales, 1997 to 2025. Years refer to
  the 12 months ending September.
- **Downloaded:** [add the date you downloaded the file]

## Method

1. **Cleaning (Excel Power Query).** Loaded ONS tables 1a, 1b and 1c.
   Removed the note rows, promoted the header row, and removed the
   England and England and Wales aggregate rows so that only the 9 English
   regions and Wales remained. Reshaped each table from wide to long format
   (one row per region per year) and converted "Year ending Sep YYYY"
   labels to a numeric year. Removed a "5 year average" summary column
   from the ratio table that was not a year.
2. **Database (SQLite, via Navicat).** Loaded the three cleaned tables
   (`median_price`, `median_earnings`, `ratio`), 290 rows each, and joined
   them on region code and year.
3. **Validation.** Recalculated the affordability ratio as median price
   divided by median earnings and compared it with the ONS ratio. All 290
   rows matched.
4. **Analysis (SQL).** Created a view combining price, earnings and the
   calculated ratio. Compared 2015 with 2025 for each region, looked at the
   ratio at key years, and found each region's peak year.
5. **Dashboard (Power BI).** Built three visuals: the ratio over time by
   region, the change in ratio from 2015 to 2025 (using a DAX measure), and
   the 2025 ratio by region.

## Dashboard

![Dashboard showing house price to earnings ratio by region](images/dashboard.png)

## Key findings

1. **Mixed picture since 2015.** Eight of the ten areas became less
   affordable between 2015 and 2025, because house prices grew faster than
   earnings. London (-0.44) and the North East (-0.15) became more
   affordable.
2. **The East Midlands moved most.** Its ratio rose by 0.74, the largest
   increase of any area.
3. **Affordability peaked in 2021.** All nine English regions had their
   highest ratio in 2021 and have eased since. Wales reached almost the
   same level in 2007 (6.59) and 2021 (6.57).
4. **Level and change tell different stories.** London is still the least
   affordable area at 10.6, more than double the North East at 5.0, even
   though both improved since 2015.

## Limitations

- The analysis shows what changed, not why. Explanations for the patterns
  would need further evidence.
- Earnings are workplace-based (where people work, not where they live),
  which matters most in areas with a lot of commuting.
- The ratio uses medians for both prices and earnings, and covers England
  and Wales only. Scotland and Northern Ireland are not included.
- The ratio does not capture mortgage rates, deposits or household
  income, all of which affect real-world affordability.
- Years refer to the 12 months ending September.

## Files

- `raw_data/` - the original ONS file, unchanged
- `cleaned_data/` - the cleaned tables (`median_price.csv`,
  `median_earnings.csv`, `ratio.csv`), the combined `affordability.csv`
  used by Power BI, and the Excel workbook with the Power Query cleaning
  steps
- `database/` - the SQLite database (`housing_affordability.db`)
- `sql/` - all queries used in the analysis
  (`housing_affordability_queries.sql`)
- `dashboard/` - the Power BI file (`housing_affordability.pbix`)
- `images/` - dashboard screenshot used in this README


