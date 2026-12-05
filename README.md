# PulsePath | From acquisition to sustained participation

**Business & Marketing Analytics · SQL · Google BigQuery**  
Deakin University | MIS784 Marketing Analytics | Academic group case | October 2026

## 1. Business context & challenge

PulsePath is a fictional healthcare social enterprise providing affordable preventive care through partner plans, digital services, pharmacies and community programmes. Having grown through acquisition, it needed a 2027 strategy to sustain service participation, improve outreach efficiency and protect equitable access.

| Registered users | Service events | Beyond normal return benchmark¹ | 60-day observed uptake² |
| :---: | :---: | :---: | :---: |
| **3,598** | **5,003** | **49.8%** | **15.3%** |

<sub>¹ Of 3,311 users with a known service date, beyond P75. ² Of 9,523 eligible user–campaign exposures.</sub>

**Business question:** How can PulsePath turn initial engagement into sustained participation and allocate outreach resources more effectively?

**Decisions to support:** When to intervene · Who to re-engage · Which outreach channels to test.

## 2. How I investigated the problem

```mermaid
flowchart TD
    A[Validate and integrate five data sources] --> B[Investigate activation and service journeys]
    B --> C[Examine repeat use and service continuity]
    C --> D[Derive return benchmarks and size inactivity]
    D --> E[Identify whom to re-engage]
    E --> F[Compare channel response, uptake and cost]
    F --> G[Check equity and propose controlled interventions]
```

**Data foundation:** Users, service records, app usage, outreach campaigns and campaign responses were linked in BigQuery. I controlled join duplication, retained app-based last-service evidence and used complete campaign follow-up windows, with a snapshot date of 31 August 2026.

[Data preparation](docs/02-data-preparation.md) · [SQL evidence](sql/) · [Data dictionary](data/README.md)

## 3. Findings — from evidence to decisions

### 01 | Is slow activation the main problem?

![Activation delay distribution](assets/original/01-activation.png)

| Activation speed | Repeat-service rate among service-record users |
| --- | ---: |
| Within 30 days | 55.8% |
| 31–60 days | 59.8% |
| Over 60 days | 53.2% |

**Insight → decision:** Although 15.2% of recorded app purchasers take over 60 days to activate, but faster activation is not consistently associated with higher repeat use. Monitor onboarding friction and investigate what happens after the first service.

### 02 | How do users move through services?

![Service activity and recorded value by service type](assets/original/02-service-mix.png)

**Insight → decision:** Telehealth accounts for 52.1% of recorded value but 29.2% of activity. Only 19.7% of repeat users used the same service type for their first two recorded services. Manage the connected service journey, not isolated service funnels. Recorded fees are not profit.

[Behavioural analysis and supporting SQL](docs/03-behavioural-analysis.md)

### 03 | When should PulsePath intervene?

Rather than assume a fixed churn cutoff, I used 2,507 observed inter-service intervals to establish behavioural benchmarks.

| P50: 114 days | P75: 220.5 days | P90: 341.4 days |
| :---: | :---: | :---: |
| Typical return | Prolonged inactivity benchmark | Extended inactivity benchmark |

![Distribution of registered users by lifecycle segment](assets/original/03-lifecycle.png)

**Insight → decision:** 1,650 users exceed P75 — 49.8% of users with known service dates (45.9% of all registered users). Prioritise timely retention interventions before prolonged inactivity; inactivity is not confirmed churn.

### 04 | Who should be re-engaged, and how?

![Three actionable reactivation groups](assets/original/04-reactivation.png)

| Priority group | Proposed intervention |
| --- | --- |
| 401 one-time users | Facilitate an appropriate second service |
| 379 historically higher-value inactive users | Targeted, proportionate win-back |
| 741 previously responsive or digitally engaged users | Relevant, lower-friction digital outreach |

**Insight → decision:** Prior behaviour supports differentiated contact rather than one generic campaign. These rule-based groups are assigned in precedence order and include at-risk users; they are not a breakdown of the 1,650 inactive users.

[Retention and reactivation methodology](docs/04-retention-and-reactivation.md)

### 05 | Which outreach channels create meaningful participation?

![Campaign response, 60-day uptake and cost comparison](assets/original/05-outreach.png)

| Decision objective | Observed leader |
| --- | --- |
| Immediate response | Partner Referral · 28.2% (4 eligible campaigns) |
| 60-day observed uptake | Social · 18.2% |
| Lowest displayed cost per observed uptake exposure | Email · $148.85 |

**Insight → decision:** Channel rankings depend on the objective. Responders record 16.9% uptake versus 14.8% for non-responders. Evaluate downstream service use alongside response and cost, then test channel allocation before scaling. Observed uptake is descriptive, not causal campaign lift.

[Outreach analysis and measurement definitions](docs/05-outreach-effectiveness.md)

### 06 | Can the strategy support equitable access?

![Participation and engagement outcomes by age and employment status](assets/original/06-equity.png)

**Insight → decision:** Outcomes vary across groups: 60-day uptake is 7.24% for users aged 65+ versus 16.79% for ages 25–34. The 65+ group has only 54 registered users, so differences require caution. Monitor access and participation by group, use consent-based behavioural targeting and avoid inferring individual health needs from demographics.

[Equity and governance](docs/06-strategic-recommendations.md) · [Equity SQL](sql/08_equity.sql)

## 4. Proposed solution — 2027 engagement strategy

| Business priority | Proposed action | Measure of success |
| --- | --- | --- |
| Retention | Trigger relevant reminders around observed return intervals | Repeat-service rate; inter-service gap |
| Reactivation | Differentiate contact by prior behaviour | Reactivation rate; cost per reactivated user |
| Outreach efficiency | Test Email, Social and Partner Referral for distinct objectives | Incremental service uptake; cost per incremental uptake |

```mermaid
flowchart LR
    A[Define eligible users and consent] --> B[Run controlled pilots]
    B --> C[Compare against holdout]
    C --> D[Review participation, cost and equity]
    D --> E[Refine or scale]
```

## 5. Conclusion

The central finding is that **sustained service participation deserves greater attention than faster activation or higher campaign response alone**. The proposed strategy connects intervention timing, behavioural segmentation and outreach allocation to meaningful service outcomes. Its effectiveness must be established through controlled pilots; no realised business impact is claimed.

## Explore the project

[Business understanding](docs/01-business-understanding.md) · [Data preparation](docs/02-data-preparation.md) · [Behavioural analysis](docs/03-behavioural-analysis.md) · [Retention and reactivation](docs/04-retention-and-reactivation.md) · [Outreach effectiveness](docs/05-outreach-effectiveness.md) · [Recommendations](docs/06-strategic-recommendations.md)

**Technical evidence:** [BigQuery SQL](sql/README.md) · [Validation](docs/validation.md)

*Source: original PulsePath academic report and supplied figures. All six figures are extracted directly from the submitted Word report at their original resolution. See [figure verification](docs/figure-verification.md). Raw datasets and full academic reports are excluded pending publication permission. This is a fictionalised academic group case, not an implemented consulting engagement.*
