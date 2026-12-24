# Recipe: Google Play subscriptions with RevenueCat

**Checked on:** 2026-12-24, in both panels with a real app, up to a test purchase. The real-time notifications step was not run: it comes from the documentation.
**Sources:** [service credentials](https://www.revenuecat.com/docs/service-credentials/creating-play-service-credentials), [Android products](https://www.revenuecat.com/docs/getting-started/entitlements/android-products), [server notifications](https://www.revenuecat.com/docs/platform-resources/server-notifications/google-server-notifications), [Play Billing setup](https://developer.android.com/google/play/billing/getting-ready), [test purchases](https://developer.android.com/google/play/billing/test/subscriptions).

`Google Cloud (service account) -> Play Console -> RevenueCat -> app`

## Names that must match
- **Entitlement:** the one the code reads must exist in RevenueCat with the same identifier. A new RevenueCat project may already have an example entitlement with another name: with it, people pay and nothing unlocks.
- **Product in RevenueCat:** `<subscription id>:<base plan id>`, for example `premium:monthly-autorenewing`.
- **Packages:** `$rc_monthly` and `$rc_annual` in the default offering, if the app reads `current.monthly` and `current.annual`.

## Order
| # | Site | What | Proof |
| --- | --- | --- | --- |
| 1 | Play Console | App created, a build with the billing library sent to internal testing | The track shows the version as active |
| 2 | Google Cloud and Play Console | Service account, its key and its invitation with the permissions in the guide. **User only:** key and access | - |
| 3 | RevenueCat, the app's page | Key file uploaded by the **user** | "Valid credentials". It can take up to 36 hours |
| 4 | Play Console, Subscriptions | Subscription (ID and name), one auto-renewing base plan per period, prices, trial offer. Save as draft | Plans and offers listed as draft |
| 5 | RevenueCat, Entitlements | The entitlement the code reads | Listed |
| 6 | RevenueCat, Products, Import | Import the plans (drafts are found too), attach each one to the entitlement | "1 Entitlement" on each |
| 7 | RevenueCat, Offerings, default | Each product in its package | Shown under the package |
| 8 | Play Console, Manage account, Google Play app settings, License testing | The same tester list as internal testing | List checked |
| 9 | Play Console | **Own approval:** activate the base plans, then the offers | "Active" in Play, "Published" in RevenueCat |
| 10 | User's phone | Test purchase | Entitlement active in RevenueCat, feature unlocked |
| 11 | Google Cloud, RevenueCat, Play Console | Real-time notifications: enable the Pub/Sub API, "Connect to Google", paste the topic in Monetization setup, send a test | "Last received" in RevenueCat |
| 12 | User's computer and Google Cloud | Delete the downloaded key file, restore any policy that was relaxed, two-step sign-in | - |

## Watch out
- **Cannot be changed or reused:** subscription ID, base plan ID, offer ID, billing period.
- **Prices:** set the base currency for all countries, then edit the exceptions. The dialog opens in the account's currency, and the conversion may be far from the price wanted in a country. The yearly plan must cost less than 12 months.
- **Trial:** the phase opens as "1 month"; change it to days. "Never had any subscription" in the app gives one trial per person.
- **Save turns into Activate** in the same position after saving a plan or an offer.
- **Activation is for the whole app,** not for a test track. While the app is only in internal testing, only testers can install it and buy.
- **No real charge:** the account on the phone must be a license tester, and the payment method must read as a test card. If a real card shows up, cancel.
- **Test time is shorter:** a trial lasts about 3 minutes, a month or a week 5, a year 30; at most 6 renewals.
- **Service account scope:** the guide asks for account permissions, which cover every app of the developer account. Tell the user when the project decided to restrict it to one app.
