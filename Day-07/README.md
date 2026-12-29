# Day 7 – Azure Resource Manager (ARM), IaC Tools, Multi-Cloud Hierarchy, Entra ID, RBAC & GCP IAM

# Day 7 – Azure Resource Manager (ARM), IaC Tools, Multi-Cloud Hierarchy, Entra ID, RBAC &amp; GCP IAM

**Date:** 29 December 2026 **Goal:** Understand how Azure Resource Manager (ARM) works under the hood, learn core ARM and IaC terminologies (Terraform, Ansible, PowerShell, Bicep), compare cloud resource hierarchies across **Azure, AWS, and GCP**, clarify **Microsoft Entra ID**, master **Azure RBAC (Scope &amp; Role Assignments)**, and learn **GCP IAM** roles and inheritance.

---

## 1. What is Azure Resource Manager (ARM)?

**Simple Meaning:** Azure Resource Manager (ARM) is the **deployment and management engine (the control plane)** behind Azure. Whether you click a button in the Azure Portal, run a command in Azure CLI, run a PowerShell script, or deploy a Terraform/Bicep file, **every request goes through the exact same ARM layer** (`management.azure.com`).

**Easy Analogy: A Hotel Front Desk** Imagine you want a room cleaned, extra towels, or a room upgrade. You do not walk straight into the hotel laundry room or kitchen—you talk to the **Front Desk**. The front desk checks your ID, verifies what you are allowed to ask for, logs the request, and coordinates the right staff behind the scenes.

- **You (via Portal, CLI, PowerShell, SDK, or IaC)** = Guest  
- **Azure Resource Manager (ARM)** = Hotel Front Desk  
- **Azure Services (VMs, Storage, Databases)** = Hotel Staff &amp; Facilities

**How ARM handles every request:**

1. Authenticates who you are (via **Microsoft Entra ID**).
2. Checks what you are allowed to do (via **Azure RBAC**).
3. Validates policies, locks, and tags.
4. Sends the approved request to the right **Resource Provider** (like `Microsoft.Compute` for VMs or `Microsoft.Storage` for Storage Accounts).

---

## 2. Creating Resource Groups with CLI &amp; IaC Tools (Multi-Cloud)

Clicking through a web portal is great for learning, but real DevOps and Cloud teams automate resource creation using **CLI commands** and **Infrastructure as Code (IaC)** tools so setups are fast, repeatable, and version-controlled in Git.

### Tools Covered in Class


| Tool                   | Type                               | Simple Meaning                                                                                           | Example Command / Role                                        |
| ---------------------- | ---------------------------------- | -------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------- |
| **Azure CLI (\`az\`)** | Command-Line Tool                  | Official terminal tool for Azure (installed on Day 2)                                                    | `az group create --name vitthal-rg --location centralindia`   |
| **Azure PowerShell**   | Scripting / CLI                    | Microsoft's automation shell (built for objects &amp; Windows/Azure admins)                              | `New-AzResourceGroup -Name vitthal-rg -Location centralindia` |
| **Bicep**              | Azure-native IaC                   | Clean, readable language built by Microsoft specifically for Azure (replaces bulky ARM JSON)             | Defines resources in `.bicep` files; no state file to manage  |
| **Terraform**          | Multi-cloud IaC                    | Most popular tool to build infrastructure across **Azure, AWS, and GCP** using one language (HCL)        | Uses a state file to track what is already created            |
| **Ansible**            | Config Management &amp; Automation | Automates both server setup (installing packages, configs) and cloud resource tasks using YAML playbooks | Agentless (connects over SSH/APIs)                            |


### Applies Across AWS &amp; GCP Too

The exact same automation mindset works in all three major clouds:

- **Azure:** Azure CLI (`az`), PowerShell (`Az`), Bicep, ARM Templates, Terraform, Ansible
- **AWS:** AWS CLI (`aws`), PowerShell (`AWS.Tools`), CloudFormation / AWS CDK, Terraform, Ansible
- **GCP:** Google Cloud CLI (`gcloud`), Terraform, Ansible

*(Bonus Tip: In Azure, Bicep is great when you are 100% on Azure because it has day-zero support for new Azure features and no state file to lock or repair. Terraform is the go-to choice when your company runs multi-cloud across AWS + Azure + GCP.)*

---

## 3. Core ARM Terminologies (Explained Simply)


| Term                   | Simple Meaning                                                                                                         | Everyday Example / Analogy                                                                                                                                                                                                                |
| ---------------------- | ---------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Resource**           | Any single manageable item you create or use in Azure                                                                  | A Virtual Machine, Storage Account, Web App, SQL Database, Virtual Network (even a Resource Group, Subscription, or Tag counts as a resource)                                                                                             |
| **Resource Group**     | A logical container that holds related resources that share the same lifecycle (deploy, update, and delete together)   | A project folder holding all parts of one app (`vitthal-rg`). Remember from Day 6: you **cannot** nest one Resource Group inside another, and each resource lives in **only one** Resource Group at a time                                |
| **Resource Provider**  | The Azure service/department responsible for supplying a specific type of resource                                     | `Microsoft.Compute` supplies VMs; `Microsoft.Storage` supplies Storage Accounts; `Microsoft.Network` supplies VNets                                                                                                                       |
| **Declarative Syntax** | A style where you state **what you want** (the final result), not the step-by-step instructions to build it            | *Declarative:* "Make sure there is a 2-bedroom house with blue paint." *Imperative:* "Pour concrete, stack 1,000 bricks, wait 2 days, then apply two coats of blue paint." ARM templates, Bicep, and Terraform all use declarative syntax |
| **ARM Template**       | A **JSON** file (`.json`) that defines Azure resources declaratively so you can deploy the exact same setup repeatedly | The blueprint file written in JSON—powerful, though verbose and harder for humans to read as it grows                                                                                                                                     |
| **Bicep File**         | A cleaner, modern IaC file (`.bicep`) for Azure that compiles into ARM JSON behind the scenes                          | A simpler, shorter blueprint language with built-in type checking, IntelliSense, and automatic dependency ordering (`dependsOn`)                                                                                                          |
| **Extension Resource** | A helper resource that attaches **extra capabilities** onto another existing resource                                  | A **Role Assignment** (grants access), a **Resource Lock** (prevents deletion), or a **Diagnostic Setting** attached to a VM, Storage Account, or Resource Group                                                                          |


### Key Resource Group Rules to Remember

- **Shared lifecycle:** Put resources together if you plan to deploy, manage, and delete them together.
- **Cross-group connections work:** A web app in one Resource Group can still connect to a database in another Resource Group.
- **Delete warning:** Deleting a Resource Group deletes every resource inside it.
- **Tags do NOT auto-inherit:** Adding a tag to a Resource Group does **not** automatically copy that tag onto the resources inside it.
- **Different regions allowed:** Resources inside a Resource Group can technically sit in different regions, though keeping them in the same region is generally recommended.
- **Instance limit:** You can deploy up to **800 instances** of a single resource type in one Resource Group (with certain resource types exempt).

---

## 4. Benefits of Azure Resource Manager (ARM)

1. **Consistent Management Layer:** Every tool (Portal, CLI, PowerShell, SDK, REST API) passes through ARM, giving identical security, policies, and results everywhere.
2. **Deploy, Manage &amp; Monitor as a Group:** Instead of configuring 15 pieces of an app separately, manage them together inside a Resource Group.
3. **Repeatable, Safe Deployments (Idempotent):** Run the same ARM template or Bicep file 10 times—ARM creates what is missing and only updates what changed, without duplicating everything.
4. **Built-in Orchestration:** ARM deploys interdependent resources in the right order (for example, creates the Virtual Network before attaching the VM) and deploys independent ones in parallel to finish faster.
5. **Security &amp; Governance Everywhere:** Apply **RBAC**, **Resource Locks**, **Azure Policy**, and **Tags** centrally after or during deployment.
6. **High Resiliency:** ARM's control plane is distributed across availability zones and backup regions in many Azure regions so request processing stays available even during localized failures or maintenance.

---

## 5. AWS Organizations Hierarchy

In AWS, large companies rarely run everything in a single AWS account. They use **AWS Organizations** to group multiple accounts together for centralized billing, security guardrails, and clean separation (like `dev`, `staging`, and `prod`).

### Class Note Clarification

Your notebook wrote `member accounts -> OU -> member accounts`—here is the exact official top-to-bottom order so you do not get tripped up in interviews:

```text
Management Account (contains the single Root)
│
└── Root (top-most container — exactly 1 per organization)
    │
    ├── Organizational Unit (OU) — e.g., Security OU / Workloads OU
    │   │
    │   ├── Nested OU (optional — OUs can nest up to 5 levels deep)
    │   │   └── Member Account(s) — e.g., Prod Account, Dev Account
    │   │
    │   └── Member Account(s)
    │
    └── Member Account(s) (can also sit directly under Root)
```

### Each Layer Explained Simply

- **Management Account:** The main AWS account that created the organization. It pays the consolidated bill for member accounts and controls the organization (you cannot change which account is the management account later, and AWS recommends not running regular business apps inside it).
- **Root:** The single parent container sitting automatically at the top of the tree.
- **Organizational Unit (OU):** A folder-like container that groups AWS accounts (or nested OUs, up to **5 levels deep**). Attach policies—like **Service Control Policies (SCPs)**—to an OU to set maximum allowed permissions for every account beneath it.
- **Member Account:** An individual AWS account where your actual resources (EC2, S3, RDS) live. Each member account can belong to **only one** organization at a time. *(Note: SCPs attached to the Root or an OU restrict member accounts, never the Management Account.)*

---

## 6. Google Cloud (GCP) Resource Hierarchy

Google Cloud uses a clean four-level parent-child structure:

```text
Organization (company node — e.g., example.com)
│
└── Folders (optional grouping — acts like OUs / departments; can be nested)
    │
    └── Projects (required to use GCP — like Subscriptions in Azure)
        │
        └── Resources (Compute Engine VMs, Cloud Storage buckets, Cloud SQL, etc.)
```

### Each Layer Explained Simply

- **Organization:** The root node representing your company. Ensures projects belong to the company—not an individual employee's personal account—so nothing disappears if someone leaves.
- **Folders:** Optional containers between Organization and Projects (similar to AWS OUs or Azure Management Groups). Useful for separating departments (`Engineering`, `Finance`) or environments (`Prod`, `Dev`). Requires an Organization node.
- **Projects:** The **core required unit** in GCP. You cannot spin up VMs, buckets, or databases without a Project. It tracks billing, APIs, collaborators, and permissions—closest in purpose to an **Azure Subscription** (or an individual **AWS Account**). Every Project has:
- **Project ID** (globally unique identifier)
- **Project Number** (auto-generated, read-only)
- **Display Name** (mutable friendly name)
- **Resources:** The actual cloud services running inside a Project.

---

### Side-by-Side Hierarchy Comparison: Azure vs. AWS vs. GCP


| Layer Role                           | Microsoft Azure                                   | AWS                                                                            | Google Cloud (GCP)                                               |
| ------------------------------------ | ------------------------------------------------- | ------------------------------------------------------------------------------ | ---------------------------------------------------------------- |
| **Company / Identity Root**          | Microsoft Entra ID Tenant + Root Management Group | Management Account + Root                                                      | Organization                                                     |
| **Department / Policy Grouping**     | Management Groups (up to 6 levels deep)           | Organizational Units (OUs, up to 5 levels deep)                                | Folders (nested)                                                 |
| **Billing &amp; Isolation Boundary** | **Subscription**                                  | **AWS Account** (Member Account)                                               | **Project**                                                      |
| **App Lifecycle Container**          | **Resource Group** (flat, 1 level only)           | *(No direct equivalent — teams use Resource Groups/Tags or separate accounts)* | *(No direct equivalent — teams use Labels or separate projects)* |
| **Actual Services**                  | Resources (VM, Storage, SQL)                      | Resources (EC2, S3, RDS)                                                       | Resources (Compute Engine, GCS, Cloud SQL)                       |


---

## 7. What is Microsoft Entra ID?

**Simple Meaning:** **Microsoft Entra ID** (formerly known as **Azure Active Directory / Azure AD**) is Microsoft's cloud-based **Identity and Access Management (IAM) service**. It acts as the digital security guard and ID office that verifies **who you are** when signing into Azure, Microsoft 365, Teams, or connected company apps.

### What Microsoft Entra ID Manages

- **Users** (employees, students, external/guest users)
- **Groups** (e.g., `DevOps-Team`, `Interns`, `DB-Admins`)
- **Applications / Service Principals &amp; Managed Identities** (identities used by software/apps instead of humans)
- **Authentication &amp; Security:** Passwords, **MFA**, Single Sign-On (SSO), Conditional Access, and **PIM** (Just-in-Time access from Day 6)

### Don't Confuse Microsoft Entra ID Roles vs. Azure RBAC Roles


| Feature              | Microsoft Entra Roles                                                                                  | Azure RBAC Roles                                                              |
| -------------------- | ------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------- |
| **What it controls** | Directory &amp; identity objects (creating users, resetting passwords, managing groups &amp; licenses) | Azure cloud resources (VMs, Storage Accounts, Resource Groups, Subscriptions) |
| **Example Role**     | Global Administrator, User Administrator                                                               | Owner, Contributor, Reader                                                    |
| **Job in one line**  | Controls **the ID office**                                                                             | Controls **the cloud infrastructure**                                         |


---

## 8. What is Azure Role-Based Access Control (RBAC)?

**Simple Meaning:** **Azure RBAC** is Azure's built-in **authorization system** (built right on top of Azure Resource Manager, included free with every subscription). While Entra ID proves **who you are** (*Authentication*), Azure RBAC decides **what you are allowed to touch** (*Authorization*).

**Golden Rule:** Nothing is accessible in Azure until someone explicitly creates a **Role Assignment**.

### Core Built-in Roles (Must Know!)


| Role Name                                   | Type                   | What It Allows                                                                                                                     | Simple Analogy                                                         |
| ------------------------------------------- | ---------------------- | ---------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| **Owner**                                   | Privileged Admin       | Full access to manage all resources **PLUS** assign roles / manage access for others                                               | Building owner (holds keys + can hand out keys)                        |
| **Contributor**                             | Privileged Admin       | Full access to create, modify, and delete resources—**cannot** assign RBAC roles to others                                         | Building manager (can fix/build anything, cannot hand out master keys) |
| **User Access Administrator**               | Privileged Admin       | Manage **who** has access to Azure resources (assign/remove RBAC roles), without necessarily managing the resources themselves     | HR / Security badge officer                                            |
| **Role Based Access Control Administrator** | Privileged Admin       | Manage Azure RBAC role assignments (more focused than User Access Administrator—does not cover non-RBAC systems like Azure Policy) | Dedicated RBAC badge officer                                           |
| **Reader**                                  | General / Job Function | View everything at that scope, **cannot** create, edit, or delete                                                                  | Visitor with a look-only tour pass                                     |


*(Note: Legacy "classic administrator" roles were fully retired by Microsoft as of May 2026—Azure access now runs through Azure RBAC role assignments.)*

### Key RBAC Limits &amp; Best Practices

- Assign roles to **Groups**, not individual users (easier to manage when people join/leave).
- Keep **very few Subscription Owners** (best practice: maximum \~3).
- Use **least privilege**—prefer specific job-function roles (like `Storage Blob Data Reader` or `Virtual Machine Contributor`) over broad `Owner`/`Contributor`.
- **Fixed Limits:** Up to **5,000 role assignments** per subscription and **500** per management group; up to **5,000 custom roles** per tenant.

---

## 9. Scope &amp; Role Assignment in Azure

Every **Role Assignment** in Azure has **exactly 3 parts**:

```text
Role Assignment  =  Security Principal (WHO)  +  Role Definition (WHAT)  +  Scope (WHERE)
```

1. **Security Principal (Who):** The identity getting access:

- **User** (e.g., `vitthal@...`)
- **Group** (e.g., `Cloud-Learners`)
- **Service Principal** (identity for an app or script)
- **Managed Identity** (automatic, passwordless identity assigned to an Azure service like a VM or Web App)

1. **Role Definition (What):** A list of allowed and disallowed operations (`Actions`, `NotActions`, `DataActions`, `NotDataActions`)—either a **built-in role** or a **custom role**.
2. **Scope (Where):** The exact boundary of resources the permission applies to.

### The 4 Scope Levels (Broadest → Narrowest)

```text
1. Management Group   (broadest — covers multiple subscriptions)
        ↓
2. Subscription       (covers all resource groups & resources inside it)
        ↓
3. Resource Group     (covers all resources inside that one group, e.g., vitthal-rg)
        ↓
4. Resource           (narrowest — covers just one VM or one Storage Account)
```

- **Inheritance rule:** Permissions assigned at a **parent scope** automatically flow **downward** to all child scopes. **Access never flows upward.**
- **Same role, huge difference:** Giving someone `Contributor` on `vitthal-rg` lets them manage only that lab folder. Giving them `Contributor` on the **Subscription** lets them create/delete resources across *every* Resource Group in that subscription!
- **Additive + Deny check:** RBAC permissions add up across assignments, unless an explicit **Deny Assignment** blocks the action.

---

## 10. GCP IAM (Identity and Access Management)

**Simple Meaning:** **GCP IAM** decides **who (Principal)** can do **what (Role / Permissions)** on **which GCP resource (Organization, Folder, Project, or individual Resource)**.

### How It Works: Principals → Permissions → Roles

- **Principals (Who):** Google Workspace / Cloud Identity user accounts, Google Groups, **Service Accounts** (for apps/VMs, e.g., `app@project-id.iam.gserviceaccount.com`), or domains.
- **Permissions:** Individual granular actions (e.g., `compute.instances.list` or `storage.objects.get`). You never assign a raw single permission directly—you bundle permissions inside a **Role**.
- **Policy Inheritance:** Just like Azure and AWS, a role granted at the **Organization** or **Folder** flows downward to every Project and Resource underneath. You cannot remove an inherited role at a lower level.

### The 3 Types of Roles in GCP IAM


| Role Type                              | Simple Meaning                                                            | Examples                                                                                                                                             | When to Use                                                                                                           |
| -------------------------------------- | ------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| **Basic Roles** *(legacy / primitive)* | Broad, project-wide access covering almost all services                   | `Viewer` (`roles/viewer`), `Editor` (`roles/editor`), `Owner` (`roles/owner`)                                                                        | Quick learning/early setup—avoid in strict production (note: IAM Conditions cannot be attached to legacy basic roles) |
| **Predefined Roles**                   | Fine-grained roles created and maintained by Google for specific services | `Compute Viewer` (`roles/compute.viewer`), `Storage Object Viewer` (`roles/storage.objectViewer`), `Billing Account Viewer` (`roles/billing.viewer`) | **Best choice for everyday production work**                                                                          |
| **Custom Roles**                       | User-built role containing *only* the exact permissions you choose        | e.g., a role with only `compute.instances.list`                                                                                                      | When every predefined role still grants too much access                                                               |


### Quick Cross-Cloud IAM Comparison


| Concept                     | Microsoft Azure                      | AWS                                                                               | Google Cloud (GCP)                        |
| --------------------------- | ------------------------------------ | --------------------------------------------------------------------------------- | ----------------------------------------- |
| **Identity Directory**      | Microsoft Entra ID                   | IAM Identity Center / IAM Users &amp; Roles                                       | Cloud Identity / Google Workspace         |
| **Broad Admin / Read**      | Owner, Contributor, Reader           | `AdministratorAccess`, `PowerUserAccess`, `ReadOnlyAccess` (AWS Managed Policies) | `Owner`, `Editor`, `Viewer` (Basic Roles) |
| **Service-Specific Access** | Built-in Job Function Roles          | AWS Managed Policies                                                              | Predefined Roles (`roles/service.name`)   |
| **Least-Privilege Custom**  | Custom Roles (JSON)                  | Customer Managed / Inline Policies (JSON)                                         | Custom Roles (`projects/.../roles/...`)   |
| **App / Service Identity**  | Managed Identity / Service Principal | IAM Role                                                                          | Service Account                           |


---

## 11. Homework (With Exact Action Plan &amp; CLI Export Commands)

### Task 1: Prepare Notes on Hierarchy, Scope &amp; RBAC (Azure, AWS, GCP) and Push to GitHub

Organize today's notes into your `multicloud-devops` repository (e.g., `day-07-arm-hierarchy-rbac.md`) and push:

```powershell
git add .
git commit -m "Add Day 7 notes: ARM, IaC, Multi-Cloud Hierarchy, Entra ID, RBAC & GCP IAM"
git push origin main
```

### Task 2: Read All Default Roles from IAM &amp; Subscription (AWS, GCP, Azure)

Where to inspect them in each Web Console:

- **Azure:** `portal.azure.com` → search **Subscriptions** → select your subscription → **Access control (IAM)** → **Roles** tab (filter by *Built-in role*). *(Also check Microsoft Entra ID → Roles and administrators for directory roles.)*
- **AWS:** `console.aws.amazon.com` → **IAM** → **Policies** → filter by **Type: AWS managed**.
- **GCP:** `console.cloud.google.com` → **IAM &amp; Admin** → **Roles** (filter by *Basic* and *Predefined*).

### Task 3: Export All Default Roles to `.csv` and `.xlsx`

Run these commands in **PowerShell** (with the CLIs you installed on Day 2 logged in) to export directly to CSV, then open each CSV in Excel and **Save As → Excel Workbook (\`.xlsx\`)**:

**1. Azure Built-In Roles → \`azure-roles.csv\`**

```powershell
az role definition list --custom-role-only false --output json `
  | ConvertFrom-Json `
  | Select-Object roleName, roleType, name, description `
  | Export-Csv -Path .\azure-roles.csv -NoTypeInformation
```

**2. AWS Managed Policies (Default) → \`aws-default-policies.csv\`**

```powershell
aws iam list-policies --scope AWS --output json `
  | ConvertFrom-Json `
  | Select-Object -ExpandProperty Policies `
  | Select-Object PolicyName, Arn, DefaultVersionId `
  | Export-Csv -Path .\aws-default-policies.csv -NoTypeInformation
```

**3. GCP Predefined / Basic Roles → \`gcp-roles.csv\`**

```powershell
gcloud iam roles list --format="csv(name,title,description,stage)" > .\gcp-roles.csv
```

*(Bonus: You can also inspect one specific role's exact permissions using \`az role definition list --name "Contributor"\`, \`aws iam get-policy-version ...\`, or \`gcloud iam roles describe roles/compute.viewer\`.)*

---

## 12. Quick Revision Summary

- **ARM** is Azure's unified control plane—every Portal click, CLI command, PowerShell script, ARM JSON, Bicep, or Terraform request passes through it.
- **IaC Tools:** **Bicep** = Azure-native, clean, no state file; **Terraform** = multi-cloud king; **Ansible** = config &amp; automation.
- **Hierarchy Equivalents:** **Azure** (`Management Group → Subscription → Resource Group → Resource`) | **AWS** (`Management Account / Root → OU → Member Account`) | **GCP** (`Organization → Folder → Project → Resource`).
- **Microsoft Entra ID** = *Who you are* (authentication &amp; directory objects). **Azure RBAC** = *What you can do on Azure resources* (authorization).
- **Role Assignment = Principal (Who) + Role Definition (What) + Scope (Where)**; access inherits downward, never upward.
- **GCP IAM** has 3 role types: **Basic** (broad: Owner/Editor/Viewer), **Predefined** (service-specific, preferred), and **Custom** (exact permissions).

