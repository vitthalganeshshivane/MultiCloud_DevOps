# Day 4 – Cloud Service Models (IaaS, PaaS, SaaS), Hybrid Cloud & Azure Portal

# Day 4 – Cloud Service Models (IaaS, PaaS, SaaS), Hybrid Cloud &amp; Azure Portal

**Date:** 23 December 2026 **Goal:** Understand the three main cloud service models (IaaS, PaaS, SaaS), learn the difference between Public, Private, and Hybrid Cloud, navigate the Azure Portal, and understand why enforcing MFA matters.

---

## 1. The Three Cloud Service Models (IaaS, PaaS, SaaS)

Cloud computing isn't all-or-nothing. You get to choose **how much you want to manage yourself** and **how much you want the cloud provider to manage for you**.

### Easy Analogy: Pizza Time!

- **On-Premises (Traditional IT):** You buy the flour, build the brick oven, make the dough, bake it, and serve it at your own table. *(You manage everything.)*
- **IaaS (Infrastructure as a Service):** You buy a **take-and-bake pizza** (oven/gas/base provided—you still top it, bake it, and clean up).
- **PaaS (Platform as a Service):** You order **pizza delivery** (the shop bakes it and brings it hot—you just set the table and bring the drinks).
- **SaaS (Software as a Service):** You go **dine at a restaurant** (you just sit down, eat, and pay—zero cooking, zero dishwashing).

---

### A. IaaS – Infrastructure as a Service

- **Simple Meaning:** Renting **virtual hardware** over the internet instead of buying physical racks of servers.
- **What You Get:** Virtual Machines (servers), virtual networks, storage disks, IP addresses, firewalls.
- **What YOU Manage:** Operating system (Windows/Linux updates &amp; patches), installed software, runtimes, apps, and your data.
- **What the Provider Manages:** Physical data centers, electricity, cooling, physical servers, cables, and virtualization layer.
- **Examples:** Azure Virtual Machines &amp; Virtual Network, AWS EC2 &amp; VPC, Google Compute Engine.
- **Best For:** Full control over server configuration, migrating legacy apps, custom DevOps setups.

### B. PaaS – Platform as a Service

- **Simple Meaning:** Renting a **ready-made environment (platform)** to run your code or database without worrying about managing operating systems or server patches.
- **What You Get:** Managed web hosting platforms, managed SQL/NoSQL databases, built-in scaling, automatic OS updates.
- **What YOU Manage:** Mainly your **application code** and your **data**.
- **What the Provider Manages:** Everything below your code—hardware, networking, OS patches, runtime updates, database backups/maintenance.
- **Examples:** Azure App Service &amp; Azure SQL Database, AWS Elastic Beanstalk &amp; RDS, Google App Engine &amp; Cloud Run.
- **Best For:** Developers who want to focus on building features and deploying fast instead of maintaining servers.

### C. SaaS – Software as a Service

- **Simple Meaning:** **Ready-to-use software** delivered over the internet (usually through a browser or app). No installation of servers, no coding, no infrastructure management—just sign in and use it.
- **What You Manage:** Mostly your account settings, user access, and your own data/files.
- **What the Provider Manages:** The *entire* application, updates, uptime, databases, servers, and physical hardware.
- **Examples (from class):** **Gmail, Zoom, Outlook, Microsoft Teams, Excel (web/365), Google Drive**—plus apps like Slack, Notion, Canva, Netflix.
- **Best For:** Everyday business and personal productivity tools.

---

### Quick Side-by-Side Comparison: Who Manages What?


| Layer                                              | On-Premises                    | IaaS                      | PaaS                     | SaaS                         |
| -------------------------------------------------- | ------------------------------ | ------------------------- | ------------------------ | ---------------------------- |
| **Data &amp; User Access**                         | You                            | You                       | You                      | You                          |
| **Application Code**                               | You                            | You                       | You                      | Provider                     |
| **Runtime &amp; Middleware**                       | You                            | You                       | Provider                 | Provider                     |
| **Operating System (OS)**                          | You                            | You                       | Provider                 | Provider                     |
| **Virtualization, Servers, Storage &amp; Network** | You                            | Provider                  | Provider                 | Provider                     |
| **Simple Tagline**                                 | *"I own &amp; run everything"* | *"Rent virtual hardware"* | *"Just bring your code"* | *"Just log in &amp; use it"* |


---

## 2. Cloud Deployment Models: Public, Private &amp; Hybrid Cloud

### A. Public Cloud

- **Simple Meaning:** Cloud infrastructure owned and operated by a third-party provider and shared securely across millions of customers over the internet (each customer's data stays isolated).
- **Major Public Cloud Service Providers:**
- **AWS** (Amazon Web Services)
- **Microsoft Azure**
- **Google Cloud Platform (GCP)**
- **Pros:** Pay only for what you use, huge global scale, zero hardware purchase upfront.

### B. On-Premises / Private Cloud

- **Simple Meaning:** Computing hardware owned and dedicated **only to one organization** (kept inside the company's own building/data center, or exclusively isolated for them).
- **Pros:** Maximum physical control and strict compliance for sensitive data.
- **Cons:** Very expensive to buy, cool, power, and maintain.

### C. Hybrid Cloud

**Formula:**

> **Hybrid Cloud = On-Premises (Private Cloud) + Public Cloud**

- **Simple Meaning:** Connecting a company's *own* private servers with a *public* cloud (like Azure or AWS) so data and apps can work together smoothly.
- **Real-Life Example:** A bank keeps ultra-sensitive customer records on its own private servers inside its headquarters (**on-prem/private**) while running its mobile app frontend and analytics on **Azure/AWS (public)** so it can handle sudden traffic spikes.
- **Why organizations love Hybrid Cloud:**
- Keeps legally regulated data in-house.
- Avoids throwing away expensive existing hardware overnight.
- Lets them move workloads to the cloud step by step.

*(Reminder from Day 1: Hybrid Cloud mixes Private + Public. Multicloud uses 2 or more Public Clouds together, like AWS + Azure + GCP.)*

---

## 3. Exploring the Azure Portal (`portal.azure.com`)

**What is \`portal.azure.com\`?** It is the main web-based dashboard (GUI) where you view, create, configure, and monitor everything in your Microsoft Azure account.

**How to navigate to All Services:**

1. Open your browser and go to **\`https://portal.azure.com\`**.
2. Sign in with your Microsoft / Azure account (and approve MFA!).
3. Click the **hamburger menu (☰)** at the top-left → select **All services** (or use the top search bar to type any service name directly).
4. Inside **All services**, services are neatly grouped by category:

- **Compute:** Virtual Machines, App Services, Kubernetes (AKS)
- **Networking:** Virtual Networks, Load Balancers, DNS
- **Storage:** Storage Accounts, Blob Storage
- **Databases:** Azure SQL, Cosmos DB
- **Identity / Management:** Microsoft Entra ID, Subscriptions, Resource Groups, Cost Management

*(Tip: Click the star icon ☆ next to services you use often so they stay pinned in your left Favorites menu!)*

---

## 4. Enforcing MFA (Why "Optional" Isn't Enough)

On Day 3, we learned *what* MFA is and *how* to turn it on for your own account. On Day 4, we focused on **enforcing MFA** across an organization.

- **Enabled / Optional MFA:** *"Please turn it on if you feel like it."* (Problem: Some users skip it—and hackers only need *one* weak account to break in.)
- **Enforced MFA:** *"Nobody is allowed to sign in without passing MFA—no exceptions."*

**How clouds enforce it:**

- **Azure / Microsoft Entra ID:** Using **Security Defaults** (built-in free baseline that requires MFA for users/admins) or **Conditional Access policies** (advanced rules like "Require MFA whenever logging in from a new device or country").
- **AWS:** Enforcing MFA on the **root account** and attaching IAM policies/Identity Center rules requiring MFA for console and API access.

---

## 5. Homework (with Step-by-Step Guide)

### Homework 1: List all services from Azure and AWS in Excel

Create a structured Excel workbook (`.xlsx`) to compare services side by side and start building your cloud vocabulary. Good columns to include:

- **Category** (Compute, Storage, Database, Networking, Security/IAM, AI/ML, DevOps)
- **AWS Service Name** (e.g., EC2, S3, RDS, VPC, IAM)
- **Azure Service Name** (e.g., Virtual Machines, Blob Storage, Azure SQL, VNet, Entra ID/RBAC)
- **Service Model** (IaaS / PaaS / SaaS)
- **Short 1-Line Purpose**

*(Bonus: Add a sheet for GCP too and a mapping sheet to make it a full Multicloud cheat sheet!)*

### Homework 2: Create GitHub repository `multicloud-devops`

*(Note: Ensure the spelling is \`multicloud-devops\`—missing the \`l\` in \`muticloud\` is easy to do when typing fast!)*

1. Sign in to **GitHub** (`https://github.com`).
2. Click **\`+\` → New repository**.
3. **Repository name:** `multicloud-devops`
4. **Description:** `Daily notes, scripts, and labs for Multicloud & DevOps learning.`
5. Choose **Public** (for portfolio visibility) or **Private** (if keeping notes private).
6. Check **Add a README file** (optional if connecting an empty local folder—if initializing from local Day 2 folder, leave unchecked so your first push has no conflicts).
7. Click **Create repository**.
8. **Connect your Day 2 local folder using Terminal (inside VS Code):**

```powershell
   git init
   git add .
   git commit -m "Initial commit: multicloud-devops setup"
   git branch -M main
   git remote add origin https://github.com/<your-username>/multicloud-devops.git
   git push -u origin main
```

---

## 6. Quick Revision Summary

- **IaaS** = virtual hardware (you manage OS + apps). **PaaS** = managed platform (you manage code + data). **SaaS** = ready-to-use app (you just log in).
- **Public Cloud** = AWS, Azure, GCP. **Hybrid Cloud** = On-Premises (Private) + Public Cloud.
- **\`portal.azure.com\` → All services** is your home base for finding Azure resources.
- **Enforcing MFA** guarantees *every* user uses a second verification step, closing the weakest link.

