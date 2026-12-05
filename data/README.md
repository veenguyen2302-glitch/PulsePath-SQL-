# Data dictionary and access
Original course CSVs are not distributed in this repository. Obtain authorised copies before reproduction. Do not commit individual records or identifiers.

| File (PulsePath_ prefix) | Columns | Grain |
|---|---|---|
| Users.csv | User_ID, Age, Gender, EmploymentStatus, IncomeBracket, Region, City, HouseholdSize | User |
| App_Usage.csv | User_ID, AvgSessionMinutes, SpendingSegment, TelehealthSpend, FirstPurchaseDaysAfterInstall, PaymentMethod, LastServiceDate | App user |
| Service_Records1.csv | User_ID, Service_ID, ServiceStartDate, ServiceEndDate, ServiceFee, ServiceType, AccessChannel | Service event |
| Outreach_Campaigns.csv | Campaign_ID, OutreachType, OutreachDate, OutreachBudget, TargetSegment | Campaign |
| Campaign_Response.csv | User_ID, Campaign_ID, ResponseFlag, CTR, EngagementCount | Response observation |

Join via User_ID and Campaign_ID at the appropriate grain. TargetSegment is campaign-level intended audience, not confirmed personal health status. ServiceFee excludes other funding and costs.
