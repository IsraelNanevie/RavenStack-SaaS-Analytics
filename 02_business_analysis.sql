-- ============================================================================
-- 1. Active MRR, ARR & Revenue Share by Plan Tier
-- Answers: Which pricing tier (Basic, Pro, Enterprise) generates the most 
-- recurring revenue, and what is our average contract value per tier?
-- ============================================================================

WITH active_subs AS (
    SELECT 
        plan_tier,
        billing_frequency,
        COUNT(DISTINCT account_id) AS active_accounts,
        COUNT(subscription_id) AS active_subscriptions,
        SUM(mrr_amount) AS total_mrr,
        SUM(arr_amount) AS total_arr,
        ROUND(AVG(mrr_amount), 2) AS avg_mrr_per_sub
    FROM subscriptions
    WHERE churn_flag = FALSE
    GROUP BY plan_tier, billing_frequency
)
SELECT 
    plan_tier,
    billing_frequency,
    active_accounts,
    total_mrr,
    total_arr,
    avg_mrr_per_sub,
    ROUND(100.0 * total_mrr / SUM(total_mrr) OVER(), 2) AS pct_of_total_mrr
FROM active_subs
ORDER BY total_mrr DESC;


-- ============================================================================
-- 2. Logo Churn vs. Revenue (MRR) Churn
-- Answers: Are we losing mostly small, cheap accounts or high-paying enterprise accounts?
-- ============================================================================

SELECT 
    plan_tier,
    COUNT(subscription_id) AS total_subs,
    SUM(CASE WHEN churn_flag = TRUE THEN 1 ELSE 0 END) AS churned_subs,
    ROUND(100.0 * SUM(CASE WHEN churn_flag = TRUE THEN 1 ELSE 0 END) / COUNT(*), 2) AS logo_churn_rate_pct,
    SUM(mrr_amount) AS total_mrr,
    SUM(CASE WHEN churn_flag = TRUE THEN mrr_amount ELSE 0 END) AS lost_mrr,
    ROUND(100.0 * SUM(CASE WHEN churn_flag = TRUE THEN mrr_amount ELSE 0 END) / SUM(mrr_amount), 2) AS mrr_churn_rate_pct
FROM subscriptions
GROUP BY plan_tier
ORDER BY mrr_churn_rate_pct DESC;


-- ============================================================================
-- 3. Quarterly Signup Cohort Retention & Lifespan
-- Answers: Are newer customer cohorts staying longer or churning faster than older cohorts?
-- ============================================================================
/*
SELECT 
    DATE_TRUNC('quarter', a.signup_date)::DATE AS signup_cohort,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    SUM(CASE WHEN a.churn_flag = FALSE THEN 1 ELSE 0 END) AS retained_accounts,
    ROUND(100.0 * SUM(CASE WHEN a.churn_flag = FALSE THEN 1 ELSE 0 END) / COUNT(DISTINCT a.account_id), 2) AS retention_rate_pct,
    ROUND(AVG(s.sub_duration_days), 1) AS avg_sub_lifespan_days
FROM accounts a
LEFT JOIN subscriptions s ON a.account_id = s.account_id
GROUP BY DATE_TRUNC('quarter', a.signup_date)
ORDER BY signup_cohort; */
-- Fix
SELECT 
    DATE_TRUNC('quarter', a.signup_date)::DATE AS signup_cohort,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    COUNT(DISTINCT CASE WHEN a.churn_flag = FALSE THEN a.account_id END) AS retained_accounts,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN a.churn_flag = FALSE THEN a.account_id END) / COUNT(DISTINCT a.account_id), 2) AS retention_rate_pct,
    ROUND(AVG(s.sub_duration_days)::NUMERIC, 1) AS avg_sub_lifespan_days
FROM accounts a
LEFT JOIN subscriptions s ON a.account_id = s.account_id
GROUP BY DATE_TRUNC('quarter', a.signup_date)
ORDER BY signup_cohort;


-- ============================================================================
-- 4. Root-Cause Churn & Refund Leakage Analysis
-- Answers: Why are customers canceling, and which churn reasons cost us the most in refunds and repeat churn?
-- ============================================================================

SELECT 
    reason_code,
    COUNT(churn_event_id) AS total_churn_events,
    COUNT(DISTINCT account_id) AS unique_accounts_churned,
    ROUND(SUM(refund_amount_usd)::NUMERIC, 2) AS total_refunds_usd,
    ROUND(AVG(refund_amount_usd)::NUMERIC, 2) AS avg_refund_usd,
    SUM(CASE WHEN preceding_downgrade_flag = TRUE THEN 1 ELSE 0 END) AS downgraded_before_churn,
    SUM(CASE WHEN is_reactivation = TRUE THEN 1 ELSE 0 END) AS previously_reactivated
FROM churn_events
GROUP BY reason_code
ORDER BY total_churn_events DESC;


-- ============================================================================
-- 5. Feature Engagement & Error Rates (Churned vs. Retained Accounts)
-- Answers: Do churned accounts use the product less—or encounter more software bugs—than retained customers?
-- ============================================================================

WITH account_usage AS (
    SELECT 
        s.account_id,
        COUNT(DISTINCT f.feature_name) AS distinct_features_used,
        SUM(f.usage_count) AS total_usage_events,
        ROUND(SUM(f.usage_duration_mins)::NUMERIC, 1) AS total_duration_mins,
        SUM(f.error_count) AS total_errors,
        SUM(CASE WHEN f.is_beta_feature = TRUE THEN 1 ELSE 0 END) AS beta_usage_records
    FROM subscriptions s
    JOIN feature_usage f ON s.subscription_id = f.subscription_id
    GROUP BY s.account_id
)
SELECT 
    a.churn_flag,
    COUNT(a.account_id) AS account_count,
    ROUND(AVG(COALESCE(u.distinct_features_used, 0))::NUMERIC, 1) AS avg_features_adopted,
    ROUND(AVG(COALESCE(u.total_usage_events, 0))::NUMERIC, 1) AS avg_usage_events,
    ROUND(AVG(COALESCE(u.total_duration_mins, 0))::NUMERIC, 1) AS avg_duration_mins,
    ROUND(AVG(COALESCE(u.total_errors, 0))::NUMERIC, 2) AS avg_errors_per_account
FROM accounts a
LEFT JOIN account_usage u ON a.account_id = u.account_id
GROUP BY a.churn_flag;


-- ============================================================================
-- 6. Customer Support Friction & Escalation Impact on Churn
-- Answers: Are slow support responses, low satisfaction scores, or ticket escalations driving customers to cancel?
-- ============================================================================

WITH ticket_metrics AS (
    SELECT 
        account_id,
        COUNT(ticket_id) AS total_tickets,
        ROUND(AVG(first_response_time_minutes)::NUMERIC, 1) AS avg_first_response_mins,
        ROUND(AVG(resolution_time_hours)::NUMERIC, 1) AS avg_resolution_hours,
        ROUND(AVG(satisfaction_score)::NUMERIC, 2) AS avg_csat_score,
        SUM(CASE WHEN escalation_flag = TRUE THEN 1 ELSE 0 END) AS escalated_tickets
    FROM support_tickets
    GROUP BY account_id
)
SELECT 
    a.churn_flag,
    COUNT(a.account_id) AS accounts_with_tickets,
    ROUND(AVG(t.total_tickets)::NUMERIC, 2) AS avg_tickets_per_account,
    ROUND(AVG(t.avg_first_response_mins)::NUMERIC, 1) AS avg_first_response_mins,
    ROUND(AVG(t.avg_resolution_hours)::NUMERIC, 1) AS avg_resolution_hours,
    ROUND(AVG(t.avg_csat_score)::NUMERIC, 2) AS avg_csat_score,
    SUM(t.escalated_tickets) AS total_escalations
FROM accounts a
JOIN ticket_metrics t ON a.account_id = t.account_id
GROUP BY a.churn_flag;


-- ============================================================================
-- 7. High-Usage Upsell & Expansion Candidates
-- Answers: Which active customers on Basic or Pro plans have usage in the top 25% of their tier—making them prime targets for an upgrade pitch?
-- ============================================================================

WITH active_account_usage AS (
    SELECT 
        a.account_id,
        a.account_name,
        a.industry,
        a.plan_tier,
        a.seats,
        COALESCE(SUM(f.usage_count), 0) AS total_usage_events,
        COUNT(DISTINCT f.feature_name) AS features_used,
        NTILE(4) OVER (
            PARTITION BY a.plan_tier 
            ORDER BY COALESCE(SUM(f.usage_count), 0) DESC
        ) AS usage_quartile
    FROM accounts a
    JOIN subscriptions s ON a.account_id = s.account_id
    LEFT JOIN feature_usage f ON s.subscription_id = f.subscription_id
    WHERE a.churn_flag = FALSE 
      AND a.plan_tier IN ('Basic', 'Pro')
    GROUP BY a.account_id, a.account_name, a.industry, a.plan_tier, a.seats
)
SELECT 
    account_id,
    account_name,
    industry,
    plan_tier,
    seats,
    total_usage_events,
    features_used
FROM active_account_usage
WHERE usage_quartile = 1
ORDER BY total_usage_events DESC
LIMIT 15;


-- ============================================================================
-- 8. Median Time-to-Churn & LTV by Acquisition Channel
-- Answers: Which marketing channel (referral_source) brings in customers who stay longest and spend the most before churning?
-- ============================================================================

WITH account_ltv AS (
    SELECT 
        a.account_id,
        a.referral_source,
        a.churn_flag,
        SUM(s.mrr_amount) AS cumulative_mrr,
        MAX(s.sub_duration_days) AS max_tenure_days
    FROM accounts a
    JOIN subscriptions s ON a.account_id = s.account_id
    GROUP BY a.account_id, a.referral_source, a.churn_flag
)
SELECT 
    referral_source,
    COUNT(account_id) AS total_accounts,
    ROUND(100.0 * SUM(CASE WHEN churn_flag = TRUE THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct,
    ROUND(AVG(cumulative_mrr)::NUMERIC, 2) AS avg_cumulative_mrr,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY max_tenure_days) AS median_tenure_days
FROM account_ltv
GROUP BY referral_source
ORDER BY avg_cumulative_mrr DESC;
