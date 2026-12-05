# 04 | Define when and whom to re-engage
[Home](../README.md) · [Previous](03-behavioural-analysis.md) · [Next](05-outreach-effectiveness.md)

## Business question
When does normal service return behaviour become inactivity, and which inactive users should be prioritised first?

## Use observed behaviour, not an arbitrary churn rule
Rather than assume a fixed churn cutoff, the analysis uses **2,507 observed inter-service intervals** to derive behavioural benchmarks.

| P50 | P75 | P90 |
| :---: | :---: | :---: |
| **114 days** | **220.5 days** | **341.4 days** |

These benchmarks create a practical lifecycle structure for monitoring and intervention.

![Figure 3. Most users fall outside the recent-activity window](../assets/original/03-lifecycle.png)

The resulting lifecycle segmentation shows:

- **Active / Recent:** 956 users (**26.6%**)
- **At-risk:** 705 users (**19.6%**)
- **Inactive:** 597 users (**16.6%**)
- **Long inactive:** 1,053 users (**29.3%**)
- **Unknown / insufficient history:** 287 users (**8.0%**)

In total, **1,650 users with known service dates exceed the P75 threshold** — **49.8%** of users with known service dates. This indicates substantial continuity risk, not confirmed churn.

## Reactivation opportunities are not all the same
![Figure 4. Reactivation opportunities require different strategies across three actionable user groups](../assets/original/04-reactivation.png)

Three practical priority groups were identified using transparent rules:

| Priority group | Users | Interpretation | Proposed action |
|---|---:|---|---|
| Previously responsive / digitally engaged inactive users | 741 | Users show some prior responsiveness or digital engagement | Lower-friction digital re-engagement |
| One-time users becoming inactive | 401 | Users need support to make an appropriate second service | Facilitate a second interaction |
| Historically higher-value inactive users | 379 | Users contributed stronger recorded value previously | Deliberate, proportionate win-back |

These groups are mutually exclusive by rule precedence: one-time at-risk/inactive users first, then historically higher-value inactive users, then previously responsive or digitally engaged inactive users. The first group includes at-risk users, so the three counts are not a breakdown solely of the 1,650 inactive users. They support differentiated action, not a one-size-fits-all reactivation campaign.

## Why this matters
The main problem is now clear: PulsePath needs a more deliberate retention and reactivation strategy anchored in observed user behaviour.

**Next:** assess which outreach channels are most useful when success is measured by downstream participation rather than immediate response alone.

[Retention SQL](../sql/05_retention.sql) · [Reactivation SQL](../sql/06_reactivation.sql)
