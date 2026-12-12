# CLAUDE.md

Project context for future Claude sessions.

## What this is

A nikah matchmaking service for Muslim families across Karnataka, starting in Shivamogga and nearby towns. The owner is Ramees. A local Muslim woman from Shivamogga, our **Rishta Coordinator** (never call her "helper"), verifies every profile by hand and handles customer care.

Right now the repo holds plans and notes only. There is no code yet.

## Decisions already made (do not reopen without asking)

- **Collected on WhatsApp.** Families share details directly on WhatsApp or by phone. No form.
- **Manual verification always.** The Rishta Coordinator calls the person or a parent and checks one ID before a profile goes in the app.
- **Invite-only app (Firebase).** The Rishta Coordinator adds each verified profile and creates a username and first password for the family, sent on WhatsApp. The family sets its own password on first login. No self sign-up.
- **Connect requests:** families ask on WhatsApp or send a request to another family in the app. App requests also reach the Rishta Coordinator, who checks both families accepted before sharing contacts.
- **What the app shows:** all profile details to logged-in families, but never phone numbers or photos. Those are shared by hand on WhatsApp.
- **Pricing:** free for the first 6 months. After that, joining and looking stay free, and the family that asks to connect pays ₹100 (UPI), only when the other family accepts. If they decline, nothing is charged. Contacts are shared only if the other family agrees. Optional happiness gifts are never asked for. No upsells, no hidden charges. (Replaced the earlier "free first year, then ₹500 for 4 months".)
- **Profiles stay until marriage.** Nobody is removed until the Rishta Coordinator confirms they married. "Engaged" and "On hold" pause a profile without deleting. Exceptions: a family's own request to delete (DPDP Act, Play Store rules) and scammers.
- **Privacy:** contacts and photos are shared only with both families' approval. ID files are deleted after checking (DPDP Act consent first). Use a separate business WhatsApp number.
- **Legal rules:** list only men 21+ and women 18+ (checked on ID). Confirm the person's own consent when a parent registers. DPDP consent before saving, matchmaking use only, delete on request. No marriage guarantees. Ramees is the grievance contact.
- **Growth order:** Shivamogga and nearby towns, then Davangere and Chikkamagaluru, then Bangalore and the rest of Karnataka.

## Files (paths are inside the `nikah` folder)

- `README.md`: summary of the idea, decisions and competitor findings.
- `docs/launch-plan.md`: the full launch plan.
- `docs/coordinator-plan.md` (and `.pdf`): the Rishta Coordinator's work plan in English, including her career path (Rishta Coordinator, Senior Coordinator, Regional Manager, Operations Head).
- `docs/coordinator-plan-roman-urdu.md` (and `.pdf`): the same plan in Roman Urdu. Keep it in step with the English version, and remake both PDFs when the plans change.

Competitor research lives in a Claude Doc: https://claude.ai/artifact/8fzx6yxzHpC2HgTcA8P5qg. Its early ideas of a Google Form and ₹2,000 to ₹3,000 pricing were dropped.

## How to write here

- Plain, simple language. Short sentences. The coordinator and families are not technical.
- Use ₹ for prices and Indian numbering (lakh) for big numbers.
- When a decision changes, update the launch plan, both coordinator plans, the README and this file together.
