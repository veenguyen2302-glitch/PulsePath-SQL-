# 02 | Build a reliable analytical foundation
[Home](../README.md) · [Previous](01-business-understanding.md) · [Next](03-behavioural-analysis.md)

| Source | Rows | Grain |
|---|---:|---|
| Users | 3,598 | User |
| App usage | 3,024 | App user |
| Service records | 5,003 | Service event |
| Outreach campaigns | 74 | Campaign |
| Campaign response | 10,863 | Response observation |

```mermaid
flowchart TD
 S[Service events] --> SS[Aggregate per user]
 R[Response observations] --> P[10,584 unique user-campaign pairs]
 P --> U[Aggregate per user]
 SS --> B[User analytical base]
 U --> B
 A[App usage] --> B
 M[Registered users] --> B
 P --> O[Exposure-level outcomes]
 S --> O
 C[Campaigns] --> O
 C --> CB[Budget aggregated separately]
 CB --> K[Channel scorecard]
 O --> K
```

## Why grain matters
| Risk | Recalculated evidence | Control |
|---|---|---|
| Raw service–response join | 4.16× fee inflation on common users | Aggregate services before joining |
| Raw budget–response join | 146.91× budget inflation | Keep budget at campaign grain |
| Duplicate exposure observations | 10,863 rows → 10,584 pairs | MAX response flag; mean CTR; sum engagement |
| Incomplete service history | 287 users lack a known service date | Reconcile app and service dates; retain Unknown |

The analysis uses a fixed snapshot of **31 August 2026** and the latest known service date from either source. Missing service records are not automatically zero activity.

**Technical evidence:** [Quality checks](../sql/01_data_quality.sql) · [User base](../sql/02_user_base.sql) · [Data dictionary](../data/README.md)
