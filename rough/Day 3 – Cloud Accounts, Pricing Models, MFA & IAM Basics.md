# Day 3 – Cloud Accounts, Pricing Models, MFA & IAM Basics

# Day 3 – Cloud Accounts, Pricing Models, MFA &amp; IAM Basics

**Date:** 22 December 2026 **Goal:** Set up free-tier cloud accounts, understand how cloud billing works, protect accounts with Multi-Factor Authentication (MFA), and learn how organizations add and invite users through IAM.

---

## 1. Free-Tier Cloud Accounts (Azure, AWS &amp; GCP)

A **free-tier account** lets students and beginners learn real cloud services without paying full price, as long as you stay within the offered credits, time limits, or free monthly usage quotas.

Most providers ask for a **debit/credit card** during signup—not to charge you right away, but to verify your real identity and prevent spam/bots (often using a temporary small verification hold like \~$1 that gets refunded/reversed).

### Quick Comparison of New-Account Free Tiers (Late 2026)


| Provider               | Free Credit / Offer                                                                                                           | Duration                                                                       | What Happens When Trial Ends                                                                                                |
| ---------------------- | ----------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------- |
| **Microsoft Azure**    | $200 free credit + selected free services                                                                                     | 30 days for the credit (plus a 12-month bundle on select services if upgraded) | Subscription is disabled unless you upgrade to Pay-As-You-Go (spending protection prevents surprise bills during the trial) |
| **AWS**                | $100 credit at signup + up to $100 more by completing activities (up to $200 total) + 30+ always-free services (e.g., Lambda) | Up to 6 months on the Free plan (or until credits run out)                     | Free plan account closes after 6 months (90-day window to reopen by upgrading)                                              |
| **Google Cloud (GCP)** | $300 welcome credit + selected always-free services                                                                           | 90 days                                                                        | Trial resources are stopped and deleted after a 30-day grace period if you don't upgrade                                    |


> **Golden Beginner Safety Habits:**
>
> 1. Set a **budget alert** before creating any resources.
>
> 2. Write down every resource you launch.
>
> 3. **Delete resources** as soon as you finish practicing.
>
> 4. Remember: "Always Free" applies only to specific sizes/limits—leaving a big paid server running burns credits fast!

*(Note: Azure also offers Azure for Students with $100 credit using an academic email address and no credit card required.)*

---

## 2. Group Formation

In class, we formed groups to mirror how real cloud and DevOps teams work:

- Real companies rarely give one person total control over everything alone.
- Teams share cloud environments, collaborate on tasks, and divide responsibilities (e.g., one person sets up networking, another manages users/IAM, another builds documentation or tracks resources).

---

## 3. Cloud Pricing Models (Free Trial, Pay-As-You-Go, Reservation)

Cloud providers let you pay in different ways depending on how predictable your usage is. Think of it like **transport or housing**:

### A. Free Trial

- **Simple Meaning:** Test-drive mode using free welcome credits for a limited time.
- **Best For:** Students, beginners, proofs-of-concept (POCs), and trying out new services safely.

### B. Pay-As-You-Go (PAYG)

- **Simple Meaning:** You pay *only* for what you actually use—like an **electricity bill** or a **taxi meter**. No long-term contract, no upfront commitment.
- **Pros:** Total flexibility; turn a server on for 2 hours, pay only for those 2 hours.
- **Cons:** Higher per-hour rate than long-term plans.
- **Best For:** Startups, unpredictable traffic, short-term experiments, or new apps where you don't yet know how much power you need.

### C. Reservation Model (Reserved Instances / Savings Plans)

- **Simple Meaning:** You promise to use a certain amount of computing power for **1 year or 3 years** in exchange for a **big discount**—like signing a yearly apartment lease instead of booking a hotel room every night.
- **Why organizations mostly use the Reservation model:**
- Companies run core systems (databases, company websites, payroll apps, email backends) 24/7 for years.
- Because that demand is steady and predictable, committing for 1–3 years saves huge amounts of money compared to paying hourly PAYG rates.
- Makes yearly IT budgets predictable for finance teams.


| Model             | Analogy                 | Commitment   | Cost Rate                  | Best For                         |
| ----------------- | ----------------------- | ------------ | -------------------------- | -------------------------------- |
| **Free Trial**    | Free gym pass           | None         | Free (within credit/limit) | Learning &amp; testing           |
| **Pay-As-You-Go** | Electricity bill / Taxi | None         | Highest per hour           | Short-term or unpredictable apps |
| **Reservation**   | Yearly house lease      | 1 or 3 years | Lowest (big discount)      | Stable, 24/7 company workloads   |


---

## 4. Multi-Factor Authentication (MFA) &amp; OTP Verification

### What is MFA?

**Multi-Factor Authentication (MFA)** means logging in with **two or more different proofs** of who you are, instead of just a password. Even if a hacker steals your password, they still cannot enter your account.

Security experts divide factors into three simple buckets:

1. **Something you know:** Password or PIN
2. **Something you have:** Your phone, an authenticator app, or a hardware security key
3. **Something you are:** Fingerprint or Face ID

### What is OTP Verification?

**OTP** stands for **One-Time Password**—a temporary numeric code (usually 6 digits) that expires quickly (often in 30–60 seconds) and can only be used once.

- **SMS / Email OTP:** Sent as a text message or email. Convenient, but slightly weaker because SIM-swapping or email hacks exist.
- **App-based TOTP (Time-based OTP):** Generated directly on your phone inside an authenticator app—even *without* internet or mobile signal! Much safer than SMS.

### Authenticator Apps: Google vs. Microsoft

In class, we discussed authenticator apps (and saw our instructor log into AWS protected with authentication):


| App                         | Key Features                                                                                                   | Best For                                                                                        |
| --------------------------- | -------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| **Google Authenticator**    | Simple, clean, generates 6-digit rolling TOTP codes, supports optional Google Account cloud backup             | Works with almost any website (AWS, GitHub, GCP, banking, etc.)                                 |
| **Microsoft Authenticator** | Generates 6-digit TOTP codes *plus* supports push notifications and number matching for Microsoft/Azure logins | Ideal for Microsoft/Azure/Entra ID accounts, and also works with AWS, GCP, and third-party apps |


> **Why cloud accounts take MFA seriously:** A single stolen cloud password lets attackers spin up expensive servers or delete company data within minutes. Always enable MFA on root/admin accounts first!

---

## 5. Azure: Identity &amp; Access Management (IAM) &amp; Inviting Users

### What is IAM?

**IAM** stands for **Identity and Access Management**. It answers two simple security questions:

1. **Authentication ("Who are you?"):** Proving your identity when you sign in (email + password + MFA).
2. **Authorization ("What are you allowed to do?"):** Deciding which servers, databases, or folders you can view, edit, or delete.

### Two Ways to Add/Invite Users in Azure (Microsoft Entra ID)

Inside Azure, you add people in two different ways depending on whether they belong to your company or outside:


| Method                                                    | Who It's For                                                                        | How It Works                                                                                                                                                | Example UPN Pattern                                                                                        |
| --------------------------------------------------------- | ----------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| **1. Create user under organization (Internal / Member)** | Your own employees, students, or staff inside your company                          | Admin creates a brand-new account *inside* the company directory and sets an initial password (no invitation email is sent—admin shares credentials safely) | `username` inside your org domain (or default `.onmicrosoft.com` tenant domain)                            |
| **2. Invite external user (Guest / B2B)**                 | Freelancers, clients, partners, or teammates using their own personal/company email | Admin sends an email invitation to their existing address. The user clicks **Accept invitation** and signs in using their *existing* account                | Tagged with `#EXT#` in the User Principal Name (format: `emailaddress#EXT#` followed by the tenant domain) |


### Bulk Operations (Managing Many Users at Once)

Imagine a company hiring 500 interns on the same day. Clicking "New User" 500 times would be painful! Azure provides **Bulk operations** using downloadable **CSV (Comma-Separated Values)** spreadsheet templates:

1. **Bulk Create:** Upload a CSV file containing rows of `Name`, `User name`, and `Initial password` to create many *internal member* accounts at once. (No invite emails are sent; you hand out credentials through your own process.)
2. **Bulk Invite:** Upload a CSV file listing external email addresses to send invitation emails to many *guest (B2B)* users at once.
3. **Bulk Delete:** Upload a CSV file listing `UserPrincipalName` or `Object ID` values to remove multiple accounts in one shot (great when a project ends or a batch of interns finishes).

> **Tip when using CSV templates:** Never delete or rename the exact column headers (or version row) inside the downloaded template, and avoid extra blank spaces before/after emails, or the upload validation will fail.

---

## 6. Assignments &amp; Homework (with Simple Guides)

### Assignment 1: Try to create a GCP Free Tier account

- Visit Google Cloud's free-tier page (`cloud.google.com/free`) and sign in with your Google account.
- Activate the $300 / 90-day trial (requires identity verification; check billing settings and avoid upgrading manually until needed).

### Homework 1: Accept Invite

- Open the email inbox you received the Azure invitation on.
- Click **Accept invitation** in the email from Microsoft Invitations.
- Review the requested permissions and click **Accept** so you are added as a guest user inside the organization's directory.

### Homework 2: Set up MFA on your account (Microsoft Authenticator app)

1. Install **Microsoft Authenticator** on your phone (Play Store / App Store).
2. Sign in to Azure / your Microsoft security info page (`mysignins.microsoft.com/security-info`).
3. Click **Add sign-in method → Authenticator app**.
4. Open the app on your phone → tap **\`+\`** → select **Work or school account** → **Scan a QR code**.
5. Scan the QR code shown on your laptop screen.
6. Approve the test notification / enter the matching number to finish setup.

### Homework 3: What is Microsoft Entra ID?

**Microsoft Entra ID** (formerly known as **Azure Active Directory / Azure AD**) is Microsoft's cloud-based **identity and access directory service**.

- Think of it as the **digital ID card office and security guard** for Microsoft's cloud.
- It stores **who** exists in an organization: users, groups, applications, and devices.
- It handles **Single Sign-On (SSO)** (one login for many apps), **MFA**, **Conditional Access** (blocking risky logins based on location/device), and syncing with on-premises Active Directory.
- It is tenant-wide—meaning one Entra ID directory can serve Azure, Microsoft 365, and thousands of SaaS apps.

### Homework 4: What is Microsoft Entra ID called in AWS and GCP?

There isn't always a single 1-to-1 name because each cloud splits identity and permissions slightly differently:


| Capability                                              | Microsoft Azure                                                      | AWS Equivalent                                                                                            | Google Cloud (GCP) Equivalent                                                                                       |
| ------------------------------------------------------- | -------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| **User/Group Directory, SSO &amp; Workforce MFA**       | **Microsoft Entra ID**                                               | **AWS IAM Identity Center** *(for workforce SSO/MFA across AWS accounts &amp; apps)*                      | **Cloud Identity** *(user/group directory, SSO, MFA)* + **Workforce Identity Federation** *(to link external IdPs)* |
| **Permissions &amp; Access Control on Cloud Resources** | **Azure RBAC** *(assigns roles at scopes using Entra ID identities)* | **AWS IAM** *(Identity and Access Management — handles both account-level users/roles AND JSON policies)* | **Google Cloud IAM** *(grants roles/policies to identities, plus IAM deny policies)*                                |


> **Easy way to remember this for interviews:**
>
> - **Azure** splits the job in two: **Entra ID** = *identities* (who you are), **Azure RBAC** = *permissions* (what you can touch).
>
> - **AWS** combines identities + policies inside **AWS IAM** per account, and uses **AWS IAM Identity Center** for centralized workforce SSO.
>
> - **GCP** uses **Cloud Identity** for managing organization users/groups and **Cloud IAM** for granting permissions.

---

## 7. Quick Revision Summary

- Free tiers give temporary credits (**Azure:** $200/30 days, **AWS:** up to $200/6 months, **GCP:** $300/90 days) + select always-free limits—always set alerts and clean up resources.
- Organizations prefer **Reservation** pricing over **Pay-As-You-Go** for steady 24/7 systems because of large discounts.
- **MFA + Authenticator apps** (Google / Microsoft Authenticator) protect accounts far better than passwords or SMS OTPs alone.
- **IAM** = Authentication (who you are) + Authorization (what you can do).
- In **Microsoft Entra ID**, internal users are **created**, external users are **invited**, and CSV templates handle **Bulk create / Bulk invite / Bulk delete**.

