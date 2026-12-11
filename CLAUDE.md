# CLAUDE.md

Project context for future Claude sessions.

## What this is

A nikah matchmaking service for Muslim families across Karnataka, starting in Shivamogga and nearby towns. The owner is Ramees. A local Muslim woman from Shivamogga (the helper) verifies every profile by hand and handles customer care.

Right now the repo holds plans and notes only. There is no code yet.

## Decisions already made (do not reopen without asking)

- **WhatsApp first.** Families share details directly on WhatsApp or by phone. No Google Form. The helper types details into a private Google Sheet.
- **Manual verification always.** The helper calls the person and a parent, checks one ID, and marks the profile "Verified". This stays manual even after the app exists.
- **The app comes later**, at about 300 verified profiles. It is for families to find a partner. Profiles can start on WhatsApp or the app, but none goes live until the helper approves it.
- **Pricing:** free for the first year. Optional "happiness gifts" are welcome but never asked for and have no set amount. After that, ₹500 for 4 months. No upsells, no hidden charges.
- **Privacy:** photos stay blurred until both families agree. Contacts are shared only with both families' approval. ID files are deleted after checking (DPDP Act consent first). Use a separate business WhatsApp number.
- **Growth order:** Shivamogga and nearby towns, then Davangere and Chikkamagaluru, then Bangalore and the rest of Karnataka.

## Files

- `README.md`: summary of the idea, decisions and competitor findings.
- `docs/launch-plan.md`: the full launch plan.
- `docs/helper-plan.md`: the helper's work plan in English.
- `docs/helper-plan-roman-urdu.md`: the same plan in Roman Urdu. Keep it in step with the English version.

Competitor research lives in a Claude Doc: https://claude.ai/artifact/8fzx6yxzHpC2HgTcA8P5qg. Its early ideas of a Google Form and ₹2,000 to ₹3,000 pricing were dropped.

## How to write here

- Plain, simple language. Short sentences. The helper and families are not technical.
- Use ₹ for prices and Indian numbering (lakh) for big numbers.
- When a decision changes, update the launch plan, both helper plans, the README and this file together.
