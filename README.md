# RavenStack-SaaS-Analytics
End-to-end  retention, churn root-cause, and upsell analysis using Python, PostgreSQL, and Power BI.
# 📊 RavenStack SaaS: Customer Retention, Churn & Product Adoption Analysis (SQL, Python & Power BI)

![Python](https://shields.io)
![PostgreSQL](https://shields.io)
![Power BI](https://shields.io)
![Gamma](https://shields.io)

## 📌 Project Overview
This end-to-end B2B SaaS **Data Analytics** and **Business Intelligence** project explores recurring revenue, customer retention, churn root causes, and product telemetry for **RavenStack** across **500 B2B accounts**, **5,000 billing contracts**, and **25,000 feature usage logs** spanning 2023–2024. The goal is to diagnose why accounts cancel across pricing tiers and acquisition channels, quantify revenue leakage, and identify high-engagement Basic and Pro customers ready for immediate upsell.

---

## 📊 Dataset
* **Relational Schema:** 5 connected tables (`accounts`, `subscriptions`, `feature_usage`, `support_tickets`, `churn_events`)
* **Scale Audited:** 500 business accounts (`390 active`, `110 churned`), 5,000 subscription records, 24,979 validated feature usage logs (`25,000` raw), 2,000 support tickets, and 600 churn events
* **Features Included:** Account ID, Company Name, Industry, Country, Company Size, Signup Date, Referral Source (`organic`, `partner`, `ads`, `event`, `other`), Plan Tier (`Basic`, `Pro`, `Enterprise`), Billing Frequency (`Monthly`, `Annual`), Seats, MRR Amount, ARR Amount, Feature Name, Usage Count, Ticket Resolution Time, CSAT Score, Churn Reason, and Refund Amount.

---

## 🛠️ Tools & Technologies
* **Python (Pandas, NumPy, SQLAlchemy):** Exploratory Data Analysis (EDA), telemetry deduplication, date standardization, CSAT imputation, and PostgreSQL ETL loading.
* **PostgreSQL:** Normalized 5-table relational database modeling, multi-table `JOIN`s, CTEs, and analytical SQL queries for cohort retention, churn leakage, and product adoption.
* **Power BI (DAX):** Star-schema data modeling, custom dark-mode UI theme (`ravenstack_dark_theme.json`), explicit DAX measures (`Active MRR`, `Active ARR`, `Account Churn Rate`, `Sub Logo Churn Rate`, `MRR Churn Rate`), and a 2-page interactive executive dashboard.
* **Gamma AI & Documentation:** 10-slide stakeholder presentation deck (`docs/RavenStack_Executive_Presentation.pptx`).

---

## ⚙️ Project Workflow & Steps

### 1. Exploratory Data Analysis & Auditing (Python)
* Profiled all 5 raw CSV tables using `.shape`, `.dtypes`, `.isnull().sum()`, `.nunique()`, and `.duplicated().sum()` to validate primary/foreign key integrity before transformation.
* Identified three systemic data issues: **21 duplicate `usage_id` records** in `feature_usage` (`25,000` raw rows), string-formatted date columns across tables, and missing `satisfaction_score` values in `support_tickets`.

### 2. Data Cleaning & ETL Loading (Python)
* Deduplicated `feature_usage` down to **24,979 clean telemetry logs**, standardized all date fields to `datetime` format, and preserved null survey scores cleanly without distorting average CSAT metrics.
* Loaded all 5 cleaned tables directly into a local **PostgreSQL** database (`saas_analytics`) via `SQLAlchemy`.

### 3. Business Analysis via SQL (PostgreSQL)
* Wrote relational SQL queries using `COUNT(DISTINCT account_id)`, CTEs, and conditional aggregations to avoid many-to-many join inflation and answer core business questions:
  * *How is Active MRR ($10.16M) and ARR ($121.92M) distributed across `Enterprise`, `Pro`, and `Basic` tiers and billing cycles?*
  * *How does contract (logo) churn compare against MRR churn within each pricing tier?*
  * *How have quarterly signup cohorts performed in retention from Q1 2023 through Q4 2024?*
  * *Which exit reasons and acquisition channels drive the highest customer churn and refund leakage?*
  * *Which active `Basic` and `Pro` accounts exhibit heavy feature breadth and usage volume suitable for upsell outreach?*

### 4. Interactive Dashboard (Power BI)
* Modeled the 5 PostgreSQL tables in **Power BI Desktop** with custom DAX measures—including a subscription-level `Sub Logo Churn Rate` measure to overcome single-direction filter propagation across plan tiers.
* Built a 2-page dark-mode report (**Page 1: Revenue, Retention & Product Telemetry** and **Page 2: Churn & Product Adoption**) with interactive slicers for **Plan Tier, Industry, and Company Size**.

### 5. Reporting & Presentation (Gamma)
* Synthesized key findings, visual insights, and five strategic recommendations into a 10-slide executive presentation deck (`docs/RavenStack_Executive_Presentation.pptx`) built with **Gamma**.

---

## 📈 Power BI Dashboard Preview

### Page 1: Executive Revenue & Retention Overview
![Revenue Retention & Product Telemetry](docs/page1_executive_overview.png)

### Page 2: Churn Drivers & Product Adoption
![Churn & Product Adoption](docs/page2_churn_adoption.png)

---

## 💡 Key Results & Business Insights
* **Enterprise Revenue Dominance:** Across **390 active accounts**, RavenStack generates **$10.16M in Active MRR ($121.92M ARR)**. **Enterprise** contracts drive **$7.6M/month** ($3.8M Annual + $3.8M Monthly)—accounting for **~74.8%** of total recurring revenue—compared to **$1.9M** from **Pro** and **$0.7M** from **Basic**.
* **Disproportionate Enterprise MRR Churn:** Overall account churn is **22.00%** (**$1.18M Lost MRR** and **$8.65K in refunds**). Within **Enterprise**, MRR churn (**10.93%**) exceeds logo churn (**9.98%**), proving that higher-value Enterprise contracts are churning faster than smaller ones. Conversely, **Pro** MRR churn (**8.56%**) is lower than logo churn (**9.67%**).
* **Strong Cohort Retention Improvement:** Active accounts per quarterly cohort rose **+74%** from **39 in Q1 2023** to **68 in Q4 2024**, while cohort churn fell nearly in half from **29.09%** down to **15.00%**.
* * **Tier-Specific Churn Drivers:** Missing **`features`** is the #1 overall cancellation driver (**114 churn events**), closely followed by **`budget` (104)** and **`support` (104)**. Slicing by tier reveals that **Enterprise** exits stem primarily from **missing features (39)** while support is lowest (**24**), whereas **Basic (37)** and **Pro (41)** exits lean heavily on **support friction**.
* **Normalized Usage Intensity Is Flat Across Tiers:** Segmenting telemetry within each plan and normalizing per subscription (`events_per_sub`) revealed that higher cumulative event totals in Basic (`586.2 vs. 511.9`) and Enterprise (`512.5 vs. 483.0`) came from churned accounts holding slightly more historical contracts (`11.2 vs. 10.2` on Basic; `10.4 vs. 9.6` on Enterprise). Per-contract usage intensity remains virtually identical across every tier (**50.8 vs. 51.9** on Basic; **50.5 vs. 48.6** on Enterprise; **49.2 vs. 51.4** on Pro)—proving raw usage volume alone cannot flag churn risk without exit feedback and downgrade signals.
* **Channel Efficiency Gap:** **`Organic`** search delivers the largest share of Active MRR (**24.93%**) with low churn (**17.54%**), and **`Partner`** referrals achieve the lowest churn rate (**14.61%**). In contrast, **`Event`** leads suffer a **30.21% churn rate**—more than double Partner churn—while contributing the smallest MRR share (**16.34%**).
* **High-Value Upsell Pipeline:** Active power users on lower tiers are hitting product ceilings, led by **Company_10** (*Cybersecurity | Basic | 18 seats | 1,053 usage events | 38/40 features*), **Company_218** (*DevTools | Pro | 11 seats | 1,005 events | 38/40 features*), and **Company_82** (*DevTools | Pro | 11 seats | 993 events | 40/40 features*).

### 🎯 Strategic Recommendations
1. **Launch a Proactive Enterprise Retention Playbook:** Trigger immediate Customer Success outreach whenever an Enterprise client downgrades or escalates a support ticket to protect the **74.8% Enterprise MRR share** and curb **10.93% MRR churn**.
2. **Capture Structured Feature Requests & Close Enterprise Product Gaps:** Because `reason_code = 'features'` logs 114 exits without naming specific missing tools—and per-contract usage volume alone does not separate churned from active accounts—add mandatory feature-request tagging to exit workflows and partner with Enterprise power users to close high-priority capability gaps.
3. **Execute an Outbound Power-User Upsell Sprint:** Have Sales pitch tier upgrades to top active Basic and Pro accounts—starting with **Company_10** (18 seats on Basic), **Company_218**, and **Company_82** (all 40 features adopted).
4. **Reallocate Acquisition Spend from Events to Partner & Organic:** Reduce marketing budget on high-churn **`Event`** campaigns (**30.21% churn**) and reinvest in **`Partner`** referral programs (**14.61% churn**) and **`Organic`** search (**24.93% MRR share**).
5. **Incentivize Annual Billing Commitments:** Offer a 10–15% annual prepayment discount at checkout to shift the ~50/50 monthly-to-annual split toward multi-quarter contracts.

---

## 🚀 How to Run This Project

1. **Clone the Repository**
   ```bash
   git clone https://github.com
   cd RavenStack-SaaS-Analytics

---

## 👤 Author
**Israel Nanevie**

Data Analyst | Excel • SQL • Python • Power BI

• 📧 Email: Israelnanevie1@gmail.com

• 🐙 GitHub: github.com/IsraelNanevie

• 💼 LinkedIn: linkedin.com/in/israel-nanevie


