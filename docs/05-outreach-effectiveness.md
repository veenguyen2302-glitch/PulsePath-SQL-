# 05 | Measure participation, not just response
[Home](../README.md) · [Previous](04-retention-and-reactivation.md) · [Next](06-strategic-recommendations.md)

## Business question
Which outreach channels appear most effective when performance is evaluated beyond headline campaign response?

## Define a fair observation window
```mermaid
flowchart LR
 A[Campaign exposure] --> B[Observe next 60 days]
 B --> C[Recorded service uptake?]
 C --> D[Exposure-level uptake measure]
```

To avoid disadvantaging recent campaigns, only campaigns with a **complete 60-day follow-up window** were included. Same-day service is excluded.

| Window | Campaigns | Eligible exposures | Uptake exposures | Rate |
|---|---:|---:|---:|---:|
| 30 days | 71 | 10,127 | 817 | 8.07% |
| 60 days | 67 | 9,523 | 1,457 | 15.30% |

## Channel performance changes when the outcome changes
![Figure 5. Channel performance changes when success is measured beyond immediate response](../assets/original/05-outreach.png)

The strongest channel depends on the management objective:

| Objective | Leading channel | Evidence |
|---|---|---:|
| Immediate response | Partner Referral | **28.2%** |
| 60-day observed uptake | Social | **18.2%** |
| Lowest displayed cost per observed uptake exposure | Email | **$148.85** |

Responders show **16.9%** uptake versus **14.8%** for non-responders, meaning response contains some information but does not fully represent business success.

## Why this matters
If PulsePath judged outreach success using response alone, it would emphasise different channels than if it judged success using downstream service participation or cost efficiency.

Partner Referral has only four eligible campaigns. Uptake is an observed association, not causal lift; overlapping exposures may share a later service. Budget per uptake exposure is not ROI.

**Decision:** test differentiated channel roles rather than reallocating spend on headline response metrics alone.

[Outreach SQL](../sql/07_outreach.sql)
