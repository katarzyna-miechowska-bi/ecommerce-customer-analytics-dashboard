# E-commerce Customer Insights Dashboard (Power BI)

An end-to-end Power BI project that analyses customer churn and lifetime value (LTV) for an e-commerce business and turns the findings into prioritised retention actions.

**Live report:** https://app.powerbi.com/view?r=eyJrIjoiYTY0MmQ3MjctNjhiYS00NTg1LWI0ZGUtZDA5NjBmMWI4NmRmIiwidCI6IjNkZmU5YWI2LTgxYmYtNDkxYy1iNjcwLTAxYzgyNGEwOWUxOSJ9

![Landing page](screenshots/01_landing.png)

---

## Business questions
* What drives customer churn and lost revenue?
* Which customer segments deliver the highest value?
* Where should retention and marketing efforts focus next?

**Audience:** Marketing Managers, CRM / Retention Teams, Product Owners.

---

## Key findings

| # | Finding | Evidence |
| --- | --- | --- |
| 1 | Churn is the main value risk. | 14.5K customers (28.9%) churned, taking $20.6M of LTV (28.6% of $72.0M). Churned and active customers have similar average LTV ($1,425 vs $1,447), so every lost customer costs roughly the average. |
| 2 | High and VIP customers carry most of the value and most of the loss. | High + VIP are 38.3% of customers, 62.1% of LTV and 69.8% of LTV lost ($14.4M). Their churn is 30.5% vs 22.6% in Mid. LTV tracks purchase frequency (r = 0.62), not order value (r = 0.15). |
| 3 | Socially engaged customers are worth more (association, not cause). | High social engagement (3.1% of customers): ≈2.1x LTV, +12 purchases, churn 16.7% vs 32.5% in Low (15.9 pp). The score partly mirrors login activity (r = 0.59). |
| 4 | Churn is concentrated in identifiable groups. | Ages 18–25 churn at 45.5% vs ~26% in older groups; tenure matters far less (44–48% across tenure bands within 18–25). Inactivity over 90 days is a narrow signal: 1,129 dormant customers ($1.89M LTV) and only ~8% of all churners. |
| 5 | Country differences are small. | ≈2% spread in average LTV and 27.3–29.9% churn across countries. |

> Impact scenarios in the report are simple arithmetic (customers × average LTV), e.g. −1 pp churn ≈ 500 customers ≈ $0.7M LTV preserved. They are illustrations, not forecasts.

---

## Dashboard pages

| Page | Preview | What it answers |
| --- | --- | --- |
| Executive Overview | ![Executive](screenshots/02_executive_overview.png) | Headline KPIs (revenue, customers, LTV, AOV, churn), revenue by country, KPIs by sign-up cohort. |
| Customer Overview | ![Customer](screenshots/03_customer_overview.png) | LTV segments, customer vs LTV contribution, country and tenure view. |
| Behavior & Engagement | ![Behavior](screenshots/04_behavior_engagement_analytics.png) | Social engagement segments, behavioural differences, LTV by login and mobile-app segment. |
| Drill-through: Mobile App Segment | ![Mobile](screenshots/05_drillthrough_mobile_app_segment.png) | Performance and churn by mobile-app usage. |
| Churn Analysis | ![Churn](screenshots/06_churn_analysis.png) | Churn by age, tenure, inactivity and LTV segment; revenue lost; high-risk group. |
| Drill-through: Customer Churn Risk | ![Risk](screenshots/07_drillthrough_customer_churn_risk.png) | Customer-level profiles behind the churn-risk segments. |
| Recommendations | ![Recs](screenshots/08_recommendations.png) | Four prioritised actions with KPI, owner, timeframe and linked chart. |

---

## Data
* **Source:** E-commerce Customer Behavior Dataset (Kaggle)
* **Size:** 50,000 customers, one row per customer, 25 columns (demographics, behaviour, purchases, LTV, `Churned` flag, sign-up quarter).
* Not included in this repository. Download the CSV from Kaggle and check the dataset's license before reusing it.
* **No dates:** the only time field is the sign-up quarter (Q1–Q4), so cohorts are static segments, not a time series.

---

## Data model
Star schema with one fact table and four dimensions (all one-to-many, single direction).

```text
Dim_Age ─────────┐
Dim_LTV_Segment ─┼──► FACT_Customers
DIM_Login_Segment│
DIM_Mobile_Segment┘
```

Helper tables (no relationships): `_Measures`, `KPI Table`, `Drivers Table`, `Dim_Country_TopN` (Top 5 countries + "Other").

Other segments (Recency, Inactivity, Social Engagement, Purchase, Membership) are columns in the fact table with hidden sort columns. At 50K rows this keeps the model simple without extra relationships or the risk of mismatched labels.

---

## Data preparation (Power Query)
* Types set explicitly; `Churned` parsed from 0/1 (also yes/no) to boolean.
* Missing or invalid values are never silently turned into zeros. They are labelled "Unknown" in every segment:
  * age < 18, > 100 or missing → Unknown
  * negative or missing days since last purchase → Unknown
  * missing social-engagement score → Unknown
  * missing mobile-app usage (10% of customers) → Unknown
  * purchases ≤ 0 → Unknown purchase segment
* All segments (age, inactivity, recency, login, mobile app, social engagement, LTV, purchase, membership) and the high-risk flag are built in Power Query. DAX is used for measures and a few display helpers.
* The source path is hard-coded in the `Source` step (see *How to open and refresh* below).

---

## Metric and segment definitions

| Metric / segment | Definition |
| --- | --- |
| Total Revenue | Σ (`Total_Purchases` × `Average_Order_Value`). Lifetime purchase revenue of the customers, not annual revenue. |
| Average Order Value | Total Revenue ÷ total purchases (weighted). |
| LTV | `Lifetime_Value` field from the dataset (not recomputed). |
| Churn Rate | Churned customers ÷ customers (`Churned` flag from the dataset). |
| Revenue Lost | Σ LTV of churned customers. |
| Dormant customers | Not churned and > 90 days since last purchase. |
| Engagement Risk Revenue | LTV of non-churned customers with login frequency < 3 and cart abandonment > 60%. |
| Behavioral Engagement Score | 0.3 × logins + 0.2 × session duration + 0.2 × pages/session + 0.2 × email open rate + 0.1 × wishlist items. Averaged over customers with complete inputs (~83%). |
| Frequent Users | Login frequency > 5. |
| LTV Segment | Low < $500 · Mid $500–1,500 · High $1,500–3,000 · VIP ≥ $3,000 |
| Social Engagement Segment | High ≥ 70 · Medium 40–69 · Low < 40 · Unknown (missing score) |
| Login Segment | Low ≤ 4 · Medium 5–14 · High ≥ 15 |
| Mobile App Segment | Low ≤ 10 · Medium 11–25 · High 26–40 · Very High > 40 · Unknown |
| Age Group | 18–25 · 26–35 · 36–45 · 46–55 · 56+ · Unknown |
| Inactivity Segment | 0–30 · 31–60 · 61–90 · 90+ days · Unknown |
| Recency Segment | Low ≤ 30 · Medium 31–60 · High 61–90 · Critical > 90 days · Unknown (includes already-churned customers) |
| Tenure | 0–1 · 1–2 · 2–4 · 4+ years |

---

## Recommendations (summary)

| Action | Why | Owner |
| --- | --- | --- |
| Make churn rate the lead KPI of the retention program and report it with LTV preserved | Churn costs $20.6M of LTV | CRM / Marketing |
| Prioritise High + VIP retention; grow Mid through repeat purchases | 62% of LTV and 70% of LTV lost sit in High + VIP | CRM / Marketing |
| Use social engagement as a targeting signal and test personalisation against a holdout group | Association only; not proven causal | CRM / Growth |
| Three triggers: 18–25 onboarding, high-risk flag (login < 3 and cart abandonment > 60%), win-back for 1,129 dormant customers | Churn is concentrated in known groups | CRM |

---

## Validation and QA
Headline numbers were reconciled against the raw CSV in Python (revenue, churn, LTV segments, country and cohort figures).

Issues found and fixed during the review:
* blanks counted as zero in segments and in Returns Rate (now Unknown or excluded);
* cohort delta labels that produced misleading ratios when no single quarter was selected;
* share measures that ignored slicers (`ALL` replaced by `ALLSELECTED`);
* inconsistent LTV segment definitions across visuals (now one definition);
* mixed revenue and LTV bases in loss metrics (labels now state which is used);
* mis-scaled cart-abandonment threshold in the risk flag (0–100 scale).

Unused columns and measures were removed (checked with Measure Killer).

---

## Limitations
* **Cohorts are not time.** There are no dates, so the "Quarterly Revenue Trend" compares sign-up cohorts. The Q4 cohort shows +29% purchases per customer at the same AOV and LTV; the cause cannot be identified in the dataset.
* **LTV is taken from the dataset.** It is only weakly related to purchases × AOV (r = 0.32), and revenue per customer ($1,618) is higher than LTV ($1,441), so revenue and LTV are reported separately and not mixed.
* **Findings are associations, not causal effects.** Impact numbers are arithmetic scenarios and should be validated with a holdout test.
* The dataset's generation process is not documented here, so the project is best read as a demonstration of method rather than conclusions about a real business.
* The "High-Risk Churn" figure (18–25 and inactive > 90 days) rests on a small group (~350 customers).

---

## Repository structure

```text
├── README.md
├── screenshots/                                
│   ├── 01_landing.png
│   ├── 02_executive_overview.png
│   ├── 03_customer_overview.png
│   ├── 04_behavior_engagement_analytics.png
│   ├── 05_drillthrough_mobile_app_segment.png
│   ├── 06_churn_analysis.png
│   ├── 07_drillthrough_customer_churn_risk.png
│   └── 08_recommendations.png
├── powerquery/                                 
├── dax/                                        
└── ecommerce_customer_insights.pbix
```

---

## How to open and refresh
1. Download `ecommerce_customer_churn_dataset.csv` from the Kaggle link above.
2. Open the `.pbix` in Power BI Desktop.
3. **Transform data → FACT_Customers → Source** and set the path to your CSV.
4. **Close & Apply**, then **Refresh**.

---

## Tools and skills
Power BI Desktop · Power Query (M) · DAX · star-schema modelling · KPI design · segmentation · data quality handling · storytelling with data · Python (reconciliation of results).
