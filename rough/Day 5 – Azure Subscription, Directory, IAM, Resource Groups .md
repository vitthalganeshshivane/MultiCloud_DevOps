# Day 5 – Azure Subscription, Directory, IAM, Resource Groups & Tags

# Day 5 – Azure Subscription, Directory, IAM, Resource Groups &amp; Tags

**Date:** 24 December 2026 **Goal:** Understand how Azure organizes accounts, billing, permissions, and resources—covering Subscriptions, Directories (Entra ID), IAM Roles, Role Assignments, Groups, Activity Logs, Resource Groups, and Tags. Also briefly covered AI and its capabilities.

---

## 1. Discussion on AI and Its Capabilities

**What is Artificial Intelligence (AI)?** AI means computer systems designed to perform tasks that normally require human intelligence—like understanding language, recognizing images, spotting patterns in data, answering questions, or generating content.

### Core Capabilities of Modern AI

- **Understanding &amp; Generating Text (Generative AI):** Summarizing documents, answering questions, drafting emails, writing code, and translating languages.
- **Coding &amp; DevOps Assistance:** Explaining error logs, generating scripts/Dockerfiles/YAML templates, automating tests, and spotting bugs faster.
- **Vision &amp; Speech:** Reading text from handwritten notes/images (OCR), identifying objects, transcribing voice to text, and generating realistic audio.
- **Data Analysis &amp; Prediction:** Spotting unusual login attempts (security/fraud detection), forecasting traffic spikes, and recommending products.
- **Cloud AI Integration:** Every major cloud offers ready-made AI APIs and platforms (e.g., Azure AI / Foundry, AWS Bedrock, Google Vertex AI) so developers can add AI into apps without training massive models from scratch.

> **Practical Reminder:** AI is a super-fast collaborator, not an infallible authority—always double-check critical outputs (especially security rules, pricing figures, and production code) before deploying them!

---

## 2. How Azure Is Organized (The Big Picture)

Azure organizes everything in a clean top-to-bottom hierarchy so companies don't mix up identities, billing, and apps:

```text
Microsoft Entra ID (Directory / Tenant)  <-- Identities: users, groups, apps
        │
        └── Azure Subscription            <-- Billing & quota boundary (the wallet)
                │
                └── Resource Group        <-- Logical folder for one app/lab (e.g., vitthal-rg)
                        │
                        └── Resources     <-- Actual things you build (VM, Storage, SQL DB, etc.)
```

---

## 3. Azure Subscription

**Simple Meaning:** An **Azure Subscription** is your **billing account and logical container** inside Azure. Think of it like a **separate credit card or wallet** tied to an Azure account.

**Why it matters:**

- Every resource you create (VM, database, storage) *must* belong to a subscription.
- All charges inside that subscription show up on that subscription's bill.
- **Real-world use:** Companies often create *separate* subscriptions for **Production**, **Testing/Dev**, and **HR/Finance** so costs, limits, and permissions never accidentally collide.

---

## 4. Directory (Tenant)

**Simple Meaning:** A **Directory** (also called a **Tenant** in **Microsoft Entra ID**) is your organization's **dedicated phonebook of identities**—it stores every user, group, and registered app belonging to your organization.

### Directory vs. Subscription (Common Confusion Cleared!)


| Feature            | Directory (Tenant / Entra ID)                  | Azure Subscription                                                       |
| ------------------ | ---------------------------------------------- | ------------------------------------------------------------------------ |
| **What it holds**  | Identities (Users, Groups, Apps, Devices)      | Cloud resources (VMs, Networks, Storage, DBs)                            |
| **Main job**       | Controls **Authentication** (*who can log in*) | Controls **Billing &amp; Resource Boundaries** (*who pays &amp; limits*) |
| **Relationship**   | One Directory can trust **many** Subscriptions | Every Subscription trusts **one** Directory                              |
| **Simple analogy** | Company **ID card office**                     | Company **bank card / department budget**                                |


---

## 5. Access Control (IAM) &amp; Built-in Roles

Inside any Subscription, Resource Group, or Resource, you'll see a menu called **Access control (IAM)**. Azure uses **RBAC (Role-Based Access Control)** to grant permissions cleanly—instead of giving custom checkboxes to every single person, you assign them a **Role**.

### Core Built-in Roles Compared


| Role                          | Create / Edit / Delete Resources? | View Resources? | Assign Roles / Manage Access for Others? | Real-World Analogy                                                                     |
| ----------------------------- | --------------------------------- | --------------- | ---------------------------------------- | -------------------------------------------------------------------------------------- |
| **Owner**                     | Yes                               | Yes             | **Yes**                                  | House owner (lives inside, renovates, AND gives keys to guests)                        |
| **Contributor**               | Yes                               | Yes             | **No**                                   | Interior contractor (can build/renovate everything, CANNOT hand out keys to strangers) |
| **Reader**                    | No                                | Yes             | No                                       | Visitor / Auditor (can look around and inspect, cannot touch anything)                 |
| **User Access Administrator** | No *(access only)*                | Access-related  | **Yes**                                  | Security guard (doesn't touch furniture, only controls who gets keys)                  |


> **Clarification on "User" from class notes:**
>
> In everyday conversation, people sometimes say *"Owner, Contributor, User."* Inside Azure RBAC:
>
> - The standard **view-only** built-in role is officially named **Reader**.
>
> - A **User** refers to a regular **account/identity** in Microsoft Entra ID (a member or guest person who signs in).
>
> - And **User Access Administrator** is the specialized built-in role specifically for managing who has access to resources.
>
> - **Best Practice (Principle of Least Privilege):** Give people only the *minimum* role they need to do their job—never hand out **Owner** to everyone!

---

## 6. Role Assignment

A **Role Assignment** is the actual rule that connects a person to a permission in a specific place. Think of it as a **3-part formula**:

> **Role Assignment = Security Principal (WHO) + Role Definition (WHAT) + Scope (WHERE)**

1. **Security Principal (WHO):** A User (e.g., `vitthal`), a Group (e.g., `DevOps-Team`), a Service Principal, or a Managed Identity.
2. **Role Definition (WHAT):** The set of permissions—such as `Owner`, `Contributor`, or `Reader`.
3. **Scope (WHERE):** The exact boundary the rule applies to—Management Group, **Subscription**, **Resource Group**, or a single **Resource**.

> **How Inheritance Works:** Permissions flow **downward** like water!
>
> If you grant `Reader` on a **Subscription**, that person automatically gets `Reader` on *every* Resource Group and Resource inside that Subscription. If you grant `Contributor` only on `vitthal-rg`, they can manage things *only* inside `vitthal-rg`—nowhere else.

---

## 7. Groups + Microsoft Entra ID

**What is a Group?** A **Group** inside **Microsoft Entra ID** is a collection of multiple users treated as one unit (for example, `Cloud-Students`, `Frontend-Devs`, or `QA-Team`).

**Why assign roles to Groups instead of individual Users?**

- **Saves time:** If 20 developers join a project, add them to the `Dev-Team` group once instead of creating 20 separate Role Assignments.
- **Safer offboarding:** When someone leaves the company or changes teams, just remove them from the group—they immediately lose access to everything that group controlled.
- **Two common group types in Entra ID:**
- **Security Group:** Used to manage access permissions to Azure resources, apps, and devices.
- **Microsoft 365 Group:** Used for collaboration (gives members a shared email, Teams space, calendar, and SharePoint folder).

---

## 8. Activity Log

**Simple Meaning:** The **Activity Log** is Azure's built-in **CCTV camera / audit diary**. It automatically records every management action taken inside your subscription or resource group.

**What it tells you:**

- **WHO** performed the action (which user/app)
- **WHAT** they did (e.g., "Delete Virtual Machine," "Create Resource Group," "Update Role Assignment")
- **WHEN** it happened (exact date &amp; timestamp)
- **STATUS** (Started, Succeeded, or Failed—plus error reasons if it failed!)

**Why DevOps &amp; Cloud engineers love it:** When something suddenly breaks or disappears, the very first place you look is the **Activity Log** to see what changed and who triggered it.

---

## 9. Resource Groups (RG)

**Simple Meaning:** A **Resource Group** is a **logical folder** inside Azure that holds related cloud resources for one project, application, or lab.

**Example:** For one web app project, you might put its Virtual Machine, Virtual Network, Storage Account, and SQL Database all inside one Resource Group called `my-webapp-rg`.

**4 Big Benefits of Resource Groups:**

1. **Clean Organization:** No messy list of unrelated resources mixed together.
2. **One-Click Cleanup:** When a class lab finishes, deleting the **Resource Group** deletes *every* resource inside it at once—saving you from forgetting a hidden billable disk!
3. **Scoped Permissions:** Give your teammate `Contributor` access *only* on `project-a-rg` without exposing `project-b-rg`.
4. **Grouped Monitoring &amp; Billing:** Easily filter costs and Activity Logs per project.

*(Note: A Resource Group has a selected Region where its metadata is stored, though resources inside it can live in other regions if needed. Always keep resources with the same lifecycle together!)*

---

## 10. Tags

**Simple Meaning:** **Tags** are simple **sticky-note labels** made of **\`Name : Value\` (Key : Value)** pairs that you attach to Resource Groups or individual Resources.

**Examples of useful tags:**

- `owner : vitthal`
- `Purpose : TestLab`
- `Environment : Dev` (or `Prod`)
- `CostCenter : Training`

**Why organizations use Tags:**

- **Cost Tracking:** Filter your monthly bill to answer *"How much did Vitthal's TestLab cost?"*
- **Ownership:** Instantly know who to contact before deleting an unknown server.
- **Automation:** Scripts can automatically shut down every VM tagged `Environment : Dev` at 8 PM to save money!

> **Good to Know:** Tags placed on a **Resource Group** do **not** automatically copy down (inherit) to child resources inside that group by default—you either tag each resource when creating it or enforce tag inheritance using Azure Policy.

---

## 11. Homework (Exact Details &amp; Step-by-Step Guide)

**Task:** Create your own Resource Group named **\`vitthal-rg\`** with these exact tags:

- **Name:** `owner` | **Value:** `vitthal`
- **Name:** `Purpose` | **Value:** `TestLab`

### Method 1: Using Azure Portal (GUI)

1. Go to **\`https://portal.azure.com\`** and sign in.
2. Search for **Resource groups** in the top search bar and open it.
3. Click **\`+ Create\`**.
4. **Basics tab:**

- **Subscription:** Select your active Azure subscription (e.g., Free Trial / Azure for Students).
- **Resource group:** Type `vitthal-rg`.
- **Region:** Pick a nearby region (for example, `(Asia Pacific) Central India` or whatever region your instructor recommended).

1. Click **Next : Tags &gt;**.
2. Add the two rows:

- Row 1 → Name: `owner` | Value: `vitthal`
- Row 2 → Name: `Purpose` | Value: `TestLab`

1. Click **Review + create** → wait for validation to say *Validation passed* → click **Create**.
2. Open `vitthal-rg` → check **Overview** (tags visible), **Access control (IAM)** (who has access), and **Activity log** (you'll see your create event recorded right there!).

### Method 2: Bonus via Azure CLI (Using Day 2 Setup!)

Once you sign in with `az login`, you can do the exact same thing in one command:

```powershell
az group create --name vitthal-rg --location centralindia --tags owner=vitthal Purpose=TestLab
```

---

## 12. Quick Revision Summary

- **Directory (Entra ID)** = identities (who can log in). **Subscription** = billing &amp; limits (who pays).
- **IAM / RBAC Roles:** **Owner** (full + manage access), **Contributor** (full, no access management), **Reader** (view only), **User Access Administrator** (manage access only).
- **Role Assignment** = **Who** (User/Group/App) + **What** (Role) + **Where** (Scope), inherited downward.
- **Groups** keep permissions clean and easy to maintain.
- **Activity Log** records every action (who did what, when, status).
- **Resource Group** = logical folder for easy grouping, access control, and one-click deletion.
- **Tags** = `Key : Value` sticky notes for tracking owners, purpose, and cloud costs.

