# 03 | Test the activation assumption
[Home](../README.md) · [Previous](02-data-preparation.md) · [Next](04-retention-and-reactivation.md)

## Business question
Is slow activation the main engagement problem, or does the larger issue emerge later in the service journey?

## Activation delay exists — but it is not the main continuity driver
![Figure 1. Activation delays reveal a meaningful long tail](../assets/original/01-activation.png)

Among **3,024 recorded app purchasers**, the median time from installation to first purchase is **29 days**. A meaningful minority activate slowly: **51.8%** activate within 30 days, **32.9%** between 31 and 60 days, and **15.2%** after 60 days.

However, slower activation does **not** consistently correspond to weaker later participation. Repeat-service rates among service-record users are **55.8%** for users activating within 30 days, **59.8%** for 31–60 days, and **53.2%** for over 60 days.

**Decision:** activation friction should be monitored, but it should not be treated as the principal business problem without further evidence.

## The service mix reveals different roles across the journey
![Figure 2. Service volume and recorded value reveal different roles across the service mix](../assets/original/02-service-mix.png)

Service activity and recorded fee value are not interchangeable. **Telehealth Consultation** contributes **29.2%** of recorded activity but **52.1%** of recorded value, while **Preventive Screening** and **Subscription Benefit** contribute more activity than value. These figures support the view that different services play different roles in the portfolio.

The original service-transition analysis also shows that only **19.7%** of repeat users use the same service type for their first two recorded services, meaning most users move across categories rather than remaining within one service lane.

**Decision:** manage connected service journeys rather than isolated service funnels.

## Why this matters
The evidence challenges the initial assumption that faster activation alone will solve the engagement problem. PulsePath's larger management issue appears to be **continuity after entry**, not simply the speed of onboarding.

**Next:** derive inactivity benchmarks from observed return behaviour and determine when intervention becomes strategically relevant.

[Activation SQL](../sql/03_activation.sql) · [Service journey SQL](../sql/04_service_journey.sql)
