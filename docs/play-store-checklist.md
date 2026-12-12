# Play Store checklist

What Google asks for before the app can go live, and what to answer. Do these after the name is final.

## 1. Developer account

- Sign up at <https://play.google.com/console>. It costs $25 once.
- A **personal** account must run a **closed test with at least 12 testers for 14 days in a row** before it can publish. Ask the Rishta Coordinator, family and friends to join early. An **organization** account (needs a D-U-N-S number for a registered business) skips this rule.
- Since 31 August 2026, new apps must target Android 16 (API 36). Our app already does.

## 2. Before uploading

- Final name in `app/brand.json`, including the `applicationId`. It can never change after the first upload.
- App icon (512 × 512) and a feature graphic (1024 × 500).
- Deploy the web pages and check these links open:
  - Privacy policy: `https://<project>.web.app/privacy`
  - Delete account: `https://<project>.web.app/delete-account`
- Fill the `[DATE]`, `[NAME]`, `[EMAIL]` and `[12 months]` gaps in `backend/hosting/privacy.html` and `terms.html`.

## 3. App content answers

| Question | Answer |
| --- | --- |
| Privacy policy | The `/privacy` link above |
| App access | "All functions need a login. Use this demo login:" give the reviewer login (see below) |
| Ads | No ads |
| Content rating | Fill the questionnaire honestly. Users can interact (send interest), but there is no chat. Expect an adult or 18+ style rating. |
| Target audience | 18 and over only |
| Category | Lifestyle (or Dating, if Google asks) |
| Account deletion | Yes, in the app (My account → Delete my account) and on the web: the `/delete-account` link |
| Government app / news / health | No |

## 4. Data safety form

| Data | Collected? | Shared? | Why |
| --- | --- | --- | --- |
| Name | Yes | No | App functionality (shown to logged-in families) |
| Phone number | Yes (typed by the Rishta Coordinator) | No | Account management. Never shown in the app |
| Date of birth / age | Yes | No | App functionality |
| Other personal info (religion, community, education, job, marital status) | Yes | No | App functionality |
| User IDs (username) | Yes | No | Account management |
| Photos, location, contacts, messages | **No** | | |
| App activity (interests, blocks, reports) | Yes | No | App functionality, fraud prevention |

- Data is encrypted in transit: **Yes**.
- Users can ask for data to be deleted: **Yes**.
- "Shared" means given to a third party. Firebase is our service provider, so it does not count as sharing.

## 5. Reviewer login

Make a real family login for the reviewer with the Rishta Coordinator's **Add profile** screen:

- Username `playreview`, a sample male profile (age 21+), city Shivamogga.
- Log in once yourself to set its password and accept the terms, then give that password to Google.
- After approval, set its status to **On hold** so families don't see it. Switch it back to **Active** before each new review.

## 6. Release steps

1. `flutter build appbundle` (see `app/README.md` for the upload key).
2. Upload to **Closed testing**, add the 12+ testers' Gmail addresses, and share the opt-in link on WhatsApp.
3. After 14 days, apply for **Production**.
4. Review usually takes a few days.
