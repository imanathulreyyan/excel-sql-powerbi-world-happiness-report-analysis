# 😊 World Happiness Report Analysis: What Drives a Happier Country?

![Excel](https://img.shields.io/badge/Excel-Cleaning%20%26%20Pivots-217346?logo=microsoftexcel&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-SQLite%20%7C%2023%20Queries-003B57?logo=sqlite&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Happiness%20Dashboard-F2C811?logo=powerbi&logoColor=black)
![Dataset](https://img.shields.io/badge/Data-World%20Happiness%20Report%202005--2023%20(Kaggle)-FFB400)

A combined **Excel + SQL + Power BI** project that answers one question: **which factors go together with a happier country, and where is the world happiest?** The same figures are produced in all three tools and checked against each other.

![Dashboard, Year = 2023](powerbi/Happiness_Dashboard_2023.png)

---

## 🎯 Business Question

Happiness scores differ by more than six points between countries, but a score alone does not say why. This project finds:

- 💰 Which factors move most closely with happiness: income, social support, life expectancy, freedom, generosity or corruption
- 🌍 Which regions are happiest and which are furthest behind
- 📈 Whether the world is getting happier over time
- 🇱🇰 Which countries are happier than their income suggests, and which are not
- 🚀 Who improved or fell the most between 2011 and 2023, and where Sri Lanka stands

---

## 🔑 Key Findings

Unless stated, figures use the **2011 to 2023** analysis period (**1,797 country-years**). The correlations (r) come from the Excel Insights sheet and use all years, 2005 to 2023; R² values come from SQL (2011 to 2023).

| # | Finding | Evidence |
|---|---|---|
| 1 | **Income moves closest with happiness** | Correlation (r) of Log GDP with happiness is **0.78**, and R² is 0.61. The poorest quarter of country-years averages **4.34**, the richest quarter **6.77** |
| 2 | **Social support and life expectancy come next** | r = **0.72** and **0.71**. Quartile averages rise from 4.35 to 6.58 (social support) and from 4.28 to 6.68 (life expectancy) |
| 3 | **Freedom matters moderately, generosity barely** | Freedom r = 0.54, corruption perceptions **-0.43** (higher corruption goes with lower happiness), generosity only **0.18** (R² 0.02 in SQL) |
| 4 | **Happy countries differ on every factor** | Countries scoring 7 and above average Log GDP **10.80**, social support **0.93** and life expectancy **70.5** years, against **8.01**, **0.65** and **55.6** for those below 4 |
| 5 | **A 2.8-point regional gap** | North America and ANZ lead at **7.15** and Western Europe follows at 6.83. Sub-Saharan Africa (**4.34**) and South Asia (4.38) are lowest |
| 6 | **The 2023 leaders are Nordic** | Finland **7.70**, Iceland 7.56 and Denmark 7.50. Afghanistan is last at **1.45** |
| 7 | **The world average is almost flat** | 5.42 in 2011 and 5.62 in 2023, with a peak of 5.73 in 2020 (only 116 countries were surveyed that year) |
| 8 | **Money is not everything** | In 2023, **11 lower-income countries are happier than their income suggests**, led by Kosovo (6.88), Brazil (6.55), El Salvador (6.48), Guatemala (6.42) and Uzbekistan (6.38) |
| 9 | **Big movers, 2011 to 2023** | Kosovo **+2.02**, El Salvador +1.74 and Bulgaria +1.71 improved most. Afghanistan **-2.39**, Lebanon -1.60 and Ghana -1.31 fell most |
| 10 | **Sri Lanka is falling behind its region** | **4.18** in 2011 and **3.60** in 2023, the 10th lowest of 138 countries and below the South Asia average of 3.96 |

**Recommendation:** for a happiness-focused policy or investment discussion, income, social support and healthy life expectancy are the three factors to look at first. Generosity and corruption perceptions need separate analysis, because their link with the overall score is weak or only moderate.

> ⚠️ These are **associations, not causes**. Richer countries also tend to have better health care and stronger social support, so the factors overlap.

---

## 🧰 Tools and Workflow

| Stage | Tool | What was done |
|---|---|---|
| 1️⃣ Clean and explore | **Microsoft Excel** | 13-step Cleaning Log, Excel Table `tblHappiness`, a region lookup table, seven PivotTables and an Insights sheet with correlations |
| 2️⃣ Query | **SQL (SQLite, DB Browser)** | 23 queries with `GROUP BY`, `CASE WHEN`, CTEs, `LAG`, `NTILE`, `RANK` and two views |
| 3️⃣ Visualise | **Power BI Desktop** | One-page yellow and white dashboard with 3 slicers (see Stage 3) |

---

## 📦 Dataset

- **Source:** [World Happiness Report 2005-2024 on Kaggle](https://www.kaggle.com/datasets/claudiodaloiso/world-happiness-report-2005-2024) (public domain, CC0)
- **Files used:** `World-happiness-report-updated_2024.csv` (the country-year panel) and `World-happiness-report-2024.csv` (used only to look up each country's region)
- **Raw size:** 2,363 rows, 165 countries, 2005 to 2023, one annual survey value per country and year
- **Final size:** the same 2,363 rows with 15 columns. **1,797 rows (2011 to 2023)** form the analysis period

The raw Kaggle files are not stored here. The cleaned file is in [`data/happy_clean.csv`](data/happy_clean.csv).

| Column | Meaning |
|---|---|
| `Country`, `Year` | Country and survey year |
| `Happiness Score` | Life evaluation on a 0 to 10 ladder (original name: Life Ladder) |
| `Log GDP` | Logarithm of GDP per capita |
| `Social Support` | Share of people who have someone to count on |
| `Life expectancy` | Healthy life expectancy at birth, in years |
| `Freedom` | Freedom to make life choices |
| `Generosity` | Donations, adjusted for income (can be negative) |
| `Corruption Perceptions` | Perceived corruption in government and business |
| `Positive Affect`, `Negative Affect` | Positive and negative feelings reported by people (survey averages) |

Columns added in Excel: `Region`, `Record Status`, `Happiness Band` and `Period`.

---

## 🧹 Data Cleaning

Every step is recorded in [`excel/World_Happiness_Cleaning_Log.csv`](excel/World_Happiness_Cleaning_Log.csv) and in the `Cleaning_Log` sheet of the workbook.

| Step | Action | Result |
|---|---|---|
| 1 | Loaded the CSV with encoding 1252 Western European so accented names read correctly | 2,363 rows, 11 columns |
| 2 | Deleted the Power Query link so Refresh All cannot overwrite the cleaned table | Table `tblHappiness` is independent |
| 3 | Renamed the 11 headers to clear business names | Consistent schema |
| 4 | Joined the regional indicator from the 2024 report into `tblRegion` | 143 countries matched |
| 5 | Added the 22 missing countries manually, using the same report region groups | **165 of 165** countries have a region |
| 6 | Standardised Türkiye to Turkiye so names match across files | 1 country |
| 7 | Checked for duplicate Country + Year records | **0 duplicates** |
| 8 | Added `Region` with a VLOOKUP and checked for unmapped rows | 0 unmapped |
| 9 | Kept blank cells as blanks and added `Record Status` | 2,097 Complete, 266 Has blanks |
| 10 | Added `Happiness Band` (7 and above, 6 to 6.9, 5 to 5.9, 4 to 4.9, Below 4) | 262, 538, 723, 619 and 221 rows |
| 11 | Added `Period` (2005-2010 and 2011-2023) | 566 and 1,797 rows |
| 12 | Analysis rule: trends, regions and drivers use 2011 to 2023 | Same rule in Excel, SQL and Power BI |
| 13 | Built 7 PivotTables and a correlation table | All point to `tblHappiness` |

Decisions and checks:

- **Blanks were not filled.** Missing values per column: Log GDP 28, Social Support 13, Life expectancy 63, Freedom 36, Generosity 81, Corruption Perceptions 125, Positive Affect 24 and Negative Affect 16. Filling them with zeros or averages would change the correlations, so Excel (`CORREL`) and SQL both skip blank pairs.
- **The early years are thin.** 2005 has only 27 countries and 2006 has 89, so a world average for those years mostly reflects who was surveyed. Trends and drivers start in 2011, where 116 to 147 countries are measured each year.
- **Regions came from the report, not from guesswork.** The 22 countries missing from the lookup were assigned using the report's own regional groups (for example Maldives and Bhutan to South Asia, and Qatar and Oman to Middle East and North Africa).
- **The panel holds annual survey values**, not the 3-year averages used in the official report rankings, so single-year scores can move more.

---

## 📊 Stage 1: Excel

File: `excel/World_Happiness_Analysis.xlsx`

The data is an Excel Table named `tblHappiness` on the `happy_raw` sheet. A second table, `tblRegion`, holds the region lookup. Seven PivotTables sit on the analysis sheet, an `Insights` sheet holds the correlations and a `Cleaning_Log` sheet holds the 13 steps.

| PivotTable | Question |
|---|---|
| P1 Year | How does the average score change by year? |
| P2 Region | Which regions are happiest (2011 to 2023)? |
| P3 Band 2023 | How many countries fall into each happiness band in 2023? |
| P4 Top 10 | Who are the 10 happiest countries in 2023? |
| P5 Bottom 10 | Who are the 10 least happy countries in 2023? |
| P6 Factors | How do the factors differ between happiness bands? |
| P7 Sri Lanka | How has Sri Lanka changed year by year? |

Correlation of each factor with the happiness score (all rows, blank pairs skipped):

| Factor | Correlation | Strength |
|---|---|---|
| Log GDP | **0.78** | Strong |
| Social Support | 0.72 | Strong |
| Life expectancy | 0.71 | Strong |
| Freedom | 0.54 | Moderate |
| Positive Affect | 0.52 | Moderate |
| Corruption Perceptions | -0.43 | Moderate (negative) |
| Negative Affect | -0.35 | Weak (negative) |
| Generosity | 0.18 | Weak |

---

## 🗄️ Stage 2: SQL

Files: [`sql/queries.sql`](sql/queries.sql) and the result screenshots in [`sql/images/`](sql/images/)

`sql/queries.sql` contains all 23 queries in six parts, numbered by part (1.1 to 6.2). Result screenshots are included for 8 key queries (2.1, 2.3, 2.4, 3.1, 4.1, 4.2, 4.5 and 4.7), linked below.

Import `data/happy_clean.csv` into DB Browser for SQLite as `happy_import` with **Column names in first line** ticked. Then run **PART 0**, which builds the typed table `happiness` (blank cells become `NULL`) and the view `v_recent` (2011 to 2023 only). Part 6 creates two views for Power BI.

| # | Query | What it answers |
|---|---|---|
| 1.1 | Preview | First rows of the table |
| 1.2 | Size | 2,363 rows, 165 countries, 2005 to 2023, 10 regions |
| 1.3 | Coverage per year | How many countries are measured each year |
| 1.4 | Missing values | Blank count for every indicator |
| 2.1 | Overall happiness | [Screenshot](sql/images/2_1_overall_happiness.png) |
| 2.2 | Bands in 2023 | Countries per happiness band |
| 2.3 | Yearly trend | [Screenshot](sql/images/2_3_yearly_trend.png) with `LAG` |
| 2.4 | Top 10 countries | [Screenshot](sql/images/2_4_top_10_countries.png) |
| 2.5 | Bottom 10 countries | Lowest scores in 2023 |
| 3.1 | Average by region | [Screenshot](sql/images/3_1_region_average.png) |
| 3.2 | Happiest country per region | `RANK() OVER (PARTITION BY ...)` |
| 4.1 | Factor averages by band | [Screenshot](sql/images/4_1_factor_averages_by_band.png) |
| 4.2 | Income quartiles | [Screenshot](sql/images/4_2_income_quartiles.png) with `NTILE(4)` |
| 4.3 | Social support quartiles | Happiness by social support quartile |
| 4.4 | Life expectancy quartiles | Happiness by life expectancy quartile |
| 4.5 | R-squared per factor | [Screenshot](sql/images/4_5_r_squared.png) |
| 4.6 | Rich but not happy, and the reverse | Income half against happiness half (2023) |
| 4.7 | Countries that beat their income | [Screenshot](sql/images/4_7_beat_their_income.png) |
| 5.1 | Biggest improvers | 2011 against 2023 |
| 5.2 | Biggest decliners | 2011 against 2023 |
| 5.3 | Sri Lanka against South Asia and the world | Year-by-year comparison |
| 6.1 | Top countries over time | `v_country_summary`, 8+ years of data |
| 6.2 | Region view check | `v_region_year` for Power BI |

```sql
-- 4.2: income quartiles against happiness
WITH q AS (
    SELECT score, gdp, NTILE(4) OVER (ORDER BY gdp) AS quartile
    FROM v_recent WHERE gdp IS NOT NULL
)
SELECT quartile, COUNT(*) AS country_years,
       ROUND(AVG(gdp), 2)   AS avg_log_gdp,
       ROUND(AVG(score), 2) AS avg_happiness
FROM q GROUP BY quartile ORDER BY quartile;
```

### 🌍 Happiness by region, 2011 to 2023

| Region | Countries | Average score |
|---|---|---|
| North America and ANZ | 4 | **7.15** |
| Western Europe | 20 | 6.83 |
| Latin America and Caribbean | 23 | 6.04 |
| East Asia | 6 | 5.78 |
| Central and Eastern Europe | 17 | 5.76 |
| Southeast Asia | 9 | 5.39 |
| Commonwealth of Independent States | 12 | 5.36 |
| Middle East and North Africa | 20 | 5.27 |
| South Asia | 8 | 4.38 |
| Sub-Saharan Africa | 44 | **4.34** |

### 💰 What separates happy from unhappy countries (by band)

| Band | Country-years | Happiness | Log GDP | Social support | Life expectancy | Freedom | Corruption |
|---|---|---|---|---|---|---|---|
| 7 and above | 190 | 7.33 | 10.80 | 0.93 | 70.5 | 0.90 | 0.44 |
| 6 to 6.9 | 434 | 6.44 | 10.29 | 0.89 | 68.2 | 0.83 | 0.72 |
| 5 to 5.9 | 549 | 5.51 | 9.49 | 0.82 | 64.8 | 0.75 | 0.80 |
| 4 to 4.9 | 449 | 4.55 | 8.52 | 0.72 | 58.9 | 0.70 | 0.79 |
| Below 4 | 175 | 3.50 | 8.01 | 0.65 | 55.6 | 0.67 | 0.77 |

### 📐 How much does each factor move with happiness? (R², 2011 to 2023)

| Factor | Country-years | Direction | R² |
|---|---|---|---|
| Log GDP | 1,773 | higher with happiness | **0.61** |
| Social Support | 1,791 | higher with happiness | 0.55 |
| Life Expectancy | 1,749 | higher with happiness | 0.54 |
| Freedom | 1,774 | higher with happiness | 0.30 |
| Corruption Perceptions | 1,695 | lower with happiness | 0.17 |
| Generosity | 1,754 | higher with happiness | 0.02 |

### 🏆 Top 10 and bottom 10 countries in 2023

| Rank | Happiest | Score | | Least happy | Score |
|---|---|---|---|---|---|
| 1 | Finland | **7.70** | | Afghanistan | **1.45** |
| 2 | Iceland | 7.56 | | Malawi | 3.27 |
| 3 | Denmark | 7.50 | | Botswana | 3.33 |
| 4 | Costa Rica | 7.38 | | Congo (Kinshasa) | 3.38 |
| 5 | Netherlands | 7.25 | | Sierra Leone | 3.47 |
| 6 | Norway | 7.25 | | Yemen | 3.53 |
| 7 | Sweden | 7.16 | | Zimbabwe | 3.57 |
| 8 | Kuwait | 7.13 | | Comoros | 3.59 |
| 9 | Australia | 7.03 | | Lebanon | 3.59 |
| 10 | Luxembourg | 7.02 | | Sri Lanka | 3.60 |

*Netherlands scores 7.255, which SQLite rounds to 7.25 and Excel and Power BI show as 7.26.*

### 💎 Happier than their income suggests (query 4.7, 2023)

Countries in the lower half for income but the upper half for happiness.

| Country | Region | Happiness | Log GDP |
|---|---|---|---|
| Kosovo | Central and Eastern Europe | 6.88 | 9.48 |
| Brazil | Latin America and Caribbean | 6.55 | 9.63 |
| El Salvador | Latin America and Caribbean | 6.48 | 9.17 |
| Guatemala | Latin America and Caribbean | 6.42 | 9.14 |
| Uzbekistan | Commonwealth of Independent States | 6.38 | 9.03 |
| Nicaragua | Latin America and Caribbean | 6.36 | 8.69 |
| Vietnam | Southeast Asia | 6.33 | 9.39 |
| Paraguay | Latin America and Caribbean | 6.21 | 9.55 |
| Philippines | Southeast Asia | 6.18 | 9.10 |
| Peru | Latin America and Caribbean | 5.94 | 9.46 |

---

## 📉 Stage 3: Power BI

Files: `powerbi/World_Happiness_Dashboard.pbix`, [`powerbi/Happiness_Dashboard_2023.pdf`](powerbi/Happiness_Dashboard_2023.pdf), [`powerbi/Happiness_Dashboard_2023.png`](powerbi/Happiness_Dashboard_2023.png) and the canvas image [`powerbi/Happiness_Dashboard_Background.png`](powerbi/Happiness_Dashboard_Background.png)

A one-page dashboard built on the cleaned data (2,363 country-years) with a custom yellow and white canvas.

- **5 KPI cards:** average happiness, change vs the previous year (green when up, red when down), countries, happiest country and strongest driver
- **6 visuals:** a country map, Top 10 happiest countries, average happiness by region, a trend line (world against Western Europe and Sub-Saharan Africa, with the peak marked), income against happiness (scatter with trend line) and countries by happiness band
- **3 slicers:** Year, Region and Country
- **Key Insights** strip with six plain-language findings from the analysis
- **Year slicer:** every visual follows it except the region chart and the trend line, which always show 2011 to 2023
- Bars and dots are coloured by score with a conditional colour scale (light yellow for lower, dark brown for higher)

The screenshot above shows the dashboard with the Year slicer set to 2023.

### 🧮 DAX measures

```dax
Avg Happiness = AVERAGE ( happy_clean[Happiness Score] )

Countries = DISTINCTCOUNT ( happy_clean[Country] )

Selected Year = MAX ( happy_clean[Year] )

Prev Year Avg =
VAR y = [Selected Year]
RETURN
    CALCULATE ( [Avg Happiness], ALL ( happy_clean[Year] ), happy_clean[Year] = y - 1 )

Change vs Prev Year =
IF ( HASONEVALUE ( happy_clean[Year] ), [Avg Happiness] - [Prev Year Avg], BLANK () )

Happiest Country =
VAR t =
    TOPN ( 1, VALUES ( happy_clean[Country] ),
           CALCULATE ( AVERAGE ( happy_clean[Happiness Score] ) ), DESC )
RETURN
    CONCATENATEX ( t, happy_clean[Country], ", " )

World Peak =
VAR v = [World]
VAR mx = MAXX ( ALLSELECTED ( happy_clean[Year] ), [World] )
RETURN
    IF ( v = mx, v, BLANK () )
```

`Strongest Driver` is a fixed label (Log GDP), taken from the Excel and SQL analysis. The three trend-line measures (`World`, `Western Europe` and `Sub-Saharan Africa`) call `[Avg Happiness]` with the region and country filters removed, so the comparison lines ignore those slicers. The other measures are in the `.pbix` file.

---

## 🗂️ Repository Structure

```
excel-sql-powerbi-world-happiness-report-analysis/
├── README.md
├── .gitignore
├── data/
│   └── happy_clean.csv        (cleaned data, 2,363 rows)
├── excel/
│   ├── World_Happiness_Analysis.xlsx
│   └── World_Happiness_Cleaning_Log.csv
├── sql/
│   ├── queries.sql
│   └── images/                (8 query result screenshots)
└── powerbi/
    ├── World_Happiness_Dashboard.pbix
    ├── Happiness_Dashboard_2023.pdf
    ├── Happiness_Dashboard_2023.png
    └── Happiness_Dashboard_Background.png
```

## ▶️ How to Reproduce

1. Download the two CSV files from the Kaggle dataset page.
2. **Excel:** load the panel with encoding 1252, follow the 13 steps in the Cleaning Log, add the region lookup, build the helper columns and the seven PivotTables.
3. **SQL:** import `data/happy_clean.csv` into DB Browser for SQLite as `happy_import` (first line as column names), then run `sql/queries.sql` from PART 0.
4. **Power BI:** open the `.pbix`, or load `data/happy_clean.csv`, add the measures and set `powerbi/Happiness_Dashboard_Background.png` as the canvas background (1920 x 1080).

---

## ⚠️ Limitations

- **Association, not cause.** Income, social support and life expectancy overlap strongly. The results show what goes together with happiness, not what produces it.
- **Survey values are self-reported** and come from different numbers of countries each year (116 to 147 between 2011 and 2023). The 2020 peak partly reflects which countries were surveyed that year.
- **2005 to 2010 is excluded from trends and drivers** because only 27 to 124 countries were measured.
- **Some indicators are blank** (for example 125 rows have no corruption perception). Blanks were kept, so each factor uses a slightly different number of country-years.
- **Generosity is adjusted for income** and can be negative, so it is not a measure of how much people give.
- **Region groups for 22 countries were assigned manually** using the report's own regional groups, because the 2024 report file did not list them.
- **Annual values, not 3-year averages.** They can differ from the rankings published in the official report.
- **Sri Lanka has no 2016 value** in this dataset.

---

## 👩‍💻 Author

**Imanathul Reyyan**
BSc Applied Data Analytics, University of Colombo

🔗 [LinkedIn](https://www.linkedin.com/in/imanathul-reyyan) · 🌐 [Portfolio](https://imanathulreyyan.github.io)

*Data: World Happiness Report 2005-2024, Kaggle (CC0).*
