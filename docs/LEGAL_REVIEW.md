# Legal and compliance review — questions for professionals

Started 2026-11-26. These are **questions to take to a South African lawyer, a
financial-services/credit advisor and a POPIA specialist** before any real user
signs up or any real money is recorded. Nothing here is legal advice, and
nothing in the code decides these questions; where the code had to pick a
default, it is listed so it can be confirmed or changed.

## 1. Stokvel status and financial-services rules
- Does StokvelX (recording contributions, showing balances, reconciliation) make the company a financial services provider, or require any licence, given it never holds or moves the money itself?
- Should groups be registered stokvels (e.g. with NASASA), and should the app require or encourage it? Are there rules about the group's bank account type?
- Are there limits on group size, contribution amounts or investment activities (category `investment`) that trigger other regulation?

## 2. Loans to members (National Credit Act)
- Do member loans with a service charge (currently 0–100%, flat or reducing balance, 1–12 months) make the group or StokvelX a credit provider under the NCA? Are there thresholds or stokvel exemptions?
- What must the loan agreement contain (cost disclosure, cooling-off, affordability assessment)?
- Is the current affordability check enough? **Code default:** a member may borrow only while active and up to date, one open loan at a time, within the group's min/max, if the vault has the money, with guarantors covered by their own confirmed contributions.
- Guarantor obligations: what must guarantors agree to, and how is that signed?

## 3. Constitution, membership agreement and e-signatures
- Review the constitution and membership agreement templates (not yet written in the app).
- Is a digital signature in the app (with stored contract hash and signature metadata) valid under the Electronic Communications and Transactions Act for these documents?
- **Code defaults to confirm against the constitution:**
  - Votes pass with more approvals than rejections (abstain neutral) if turnout reaches the group quorum (default 50%); otherwise they expire.
  - Missed contributions: 1 → payment due, 2 → at risk, 3+ → eligible for removal, with a 7-day grace period before an administrator may decide. Contributed capital is never taken automatically.
  - Payout, expenditure and investment decisions need Administrator + Treasurer sign-off after the vote.
  - A treasurer cannot confirm their own payment.
- What happens to a removed or resigning member's contributions, and when must they be paid out?

## 4. POPIA (Protection of Personal Information Act)
- Appoint and register an Information Officer with the Information Regulator.
- Lawful basis and consent wording for: mobile number and email, ID document upload and checks, WhatsApp messages, sharing a member's payment status with their group.
- Retention periods: financial records, ID documents, audit logs (currently append-only and never deleted), rejected applications, expired OTPs and sessions.
- Data-subject requests: access, correction, deletion (not yet built). How does deletion work with records the group must keep?
- Hosting outside South Africa: cross-border transfer rules if the database is not in an SA region.
- Data breach notification plan and contacts.
- Special care: ID numbers are sensitive; only administrators/treasurers see proof of payment (5-minute links). Confirm who should see what.

## 5. Consumer-facing terms
- Terms of use and privacy policy (needed for the app stores too).
- Clear statement that Avalanche Fuji TEST tokens have no value and are not rand.
- Disclaimers about what StokvelX does and does not guarantee (it records; it does not hold or move money).

## 6. Payments and messaging providers
- Contract terms with the chosen SMS provider (not yet chosen — needs approval) and later a payment provider and WhatsApp Business provider, including where they process personal data.
