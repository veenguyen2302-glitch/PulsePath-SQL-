# 06 | Turn evidence into a measurable strategy
[Home](../README.md) · [Previous](05-outreach-effectiveness.md)

## Business question
How should PulsePath translate the findings into a 2027 engagement strategy that is measurable, practical and responsible?

## Equity and access must remain visible
![Figure 6. Engagement outcomes vary across selected user groups](../assets/original/06-equity.png)

The descriptive comparison shows that engagement outcomes vary across age and employment groups:

- Ages **25–34** show the highest 60-day uptake at **16.79%**.
- Ages **65+** show lower 60-day uptake at **7.24%**, but the sample is small (**54 users**).
- Among employment groups, **Unemployed** users show the highest 60-day uptake at **17.30%**, while **Student** users show **12.78%**.
- Repeat rate is strongest among **Part-time** users (**59.01%**) and weakest among **Unemployed** users (**47.55%**).

These differences are descriptive only. They support monitoring and governance, not demographic targeting as a proxy for individual need.

## Proposed 2027 strategy
| Finding | Proposed action | Success measure |
|---|---|---|
| Inactivity is the larger issue | Introduce lifecycle-triggered retention and early intervention | Repeat-service rate; inter-service interval; return to active |
| Inactive users differ in prior behaviour | Differentiate reactivation by transparent behavioural rules | Reactivation rate; cost per reactivated user; later service use |
| Channel rankings change by objective | Optimise outreach using participation and cost, not response alone | Incremental service uptake; cost efficiency; contact burden |

```mermaid
flowchart LR
 A[Define eligibility and consent] --> B[Run controlled pilots]
 B --> C[Compare against holdout]
 C --> D[Review participation, cost and equity]
 D --> E[Refine or scale]
 E -.-> B
```
*Proposed rollout, not implemented.*

## Conclusion
PulsePath's 2027 challenge is best addressed through three connected moves: **lifecycle-triggered retention**, **differentiated reactivation** and **outcome-focused outreach allocation**. The strategy should be validated through controlled pilots before any scaled implementation or business-impact claim is made.

[Equity SQL](../sql/08_equity.sql) · [Validation and limitations](validation.md)
