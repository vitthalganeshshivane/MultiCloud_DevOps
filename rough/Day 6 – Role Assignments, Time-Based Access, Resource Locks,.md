# Day 6 – Role Assignments, Time-Based Access, Resource Locks, Git/GitHub & Azure Storage

# Day 6 – Role Assignments, Time-Based Access, Resource Locks, Git/GitHub &amp; Azure Storage

**Date:** 25 December 2026 **Goal:** Manage and update Azure role assignments, understand time-based (Just-in-Time) access, review Azure's resource hierarchy and nesting rules, protect resources with Resource Locks, strengthen Git and GitHub fundamentals, create an Azure Storage Account, and learn all four core Azure Storage services (Blob, File, Table, and Queue).

---

## 1. Removing and Changing Role Assignments (Azure IAM)

On Day 5, we learned how to create a **Role Assignment** (`Who` + `What Role` + `Where / Scope`). On Day 6, we looked at how to **change** or **remove** those permissions when someone switches teams, finishes a lab, or no longer needs access.

### Why You Often Change or Remove Instead of Editing In Place

In Azure RBAC (Role-Based Access Control), you generally **cannot** directly swap the role name inside an existing role assignment line (for example, turning `Contributor` into `Reader` inside the same record). Instead, the standard workflow is:

1. **Assign the new role** first (if replacing access, so the user isn't temporarily locked out).
2. **Remove the old role assignment** (for example, removing `Contributor` so they only keep `Reader` — following the *Principle of Least Privilege*).

*(Note: Azure does let you edit certain parts of an assignment like its description or eligible/active schedule when using Privileged Identity Management, or swap a user's access by adding/removing them from an Entra ID Group that already holds the role.)*

### Step-by-Step in Azure Portal (GUI)

1. Open **\`portal.azure.com\`** and go to the right **Scope** (Subscription, Resource Group like `vitthal-rg`, or individual Resource).
2. Click **Access control (IAM)** in the left menu.
3. Open the **Role assignments** tab.
4. Find the user or group row you want to update:

- **To remove access:** Check the box next to the assignment (or click the `...` menu) → click **Remove** → confirm **Yes**.
- **To change access:** Click **\`+ Add\` → \`Add role assignment\`** to grant the new role, then remove the old role row.

> **Important Heads-Up:**
>
> - **Inherited roles:** If you see a role labeled `Subscription (Inherited)` while viewing a Resource Group, you must move *up* to the Subscription scope to remove it—Azure blocks removing an inherited assignment from a lower level.
>
> - **Permission required:** You typically need **Owner** or **User Access Administrator** permissions at that scope to add or remove role assignments.
>
> - **Propagation delay:** Newly added or removed role assignments can take a short while (often a few seconds up to several minutes) to take full effect across cached sessions.

---

## 2. Time-Based Access (Just-in-Time / Temporary Access)

**Simple Meaning:** Instead of giving someone powerful admin rights permanently (24/7, 365 days a year), **time-based access** lets them hold elevated permissions **only for a limited window**—for example, 2 hours to fix a broken server or 1 day to finish a deployment.

### Easy Analogy: A Hotel Keycard vs. a House Key

- **Permanent Access:** Giving a plumber a permanent brass copy of your house key forever.
- **Time-Based Access:** Giving the plumber a **temporary hotel keycard** that works only from 2:00 PM to 4:00 PM and automatically stops working at 4:01 PM.

### Why Organizations Use Time-Based Access

- **Smaller attack window:** If a developer's password leaks on a weekend when no admin session is active, the attacker gets far less access.
- **Fewer accidental mistakes:** An engineer doing routine reading doesn't accidentally delete a production database.
- **Clean audit trail:** Every time someone activates temporary access, they usually provide a reason (ticket number or justification), which gets logged for security reviews.

### How Azure Provides Time-Based Access

1. **Microsoft Entra Privileged Identity Management (PIM):**

- Users are assigned **Eligible** roles instead of **Active** roles.
- When they need to work, they click **Activate**, optionally pass MFA / manager approval / give a justification, and receive access for a set duration (for example, 1–8 hours) before it expires automatically.
- *(Note: Full PIM features typically require a paid license tier such as Microsoft Entra ID P2 or Entra ID Governance.)*

1. **Time-Limited Access Tokens (Data Access):** For services like Azure Storage, you can generate **SAS (Shared Access Signature)** tokens that grant access to specific files or containers with a strict **start time and expiry time**.
2. **Manual Review / Expiration:** On basic/free tiers without PIM, teams sometimes remove temporary role assignments after a task ends and track start/end dates in their task tracker.

---

## 3. Azure Hierarchy &amp; The Resource Group Nesting Rule

Remember the full top-to-bottom chain from class:

```text
Directory (Microsoft Entra ID / Tenant)
    │
    └── Subscription
            │
            └── Resource Group (e.g., vitthal-rg)
                    │
                    └── Individual Resources (VM, Storage Account, SQL DB, VNet, etc.)
```

*(Note: Larger companies can also place Management Groups above Subscriptions to group multiple subscriptions together and apply company-wide policies or permissions at once.)*

### Quick Meaning of Each Level


| Level                    | Simple Job                                                     | Analogy                           |
| ------------------------ | -------------------------------------------------------------- | --------------------------------- |
| **Directory (Tenant)**   | Holds identities (users, groups, apps) and handles sign-in     | Company **ID office**             |
| **Subscription**         | Billing boundary, spending tracking, and quota limits          | Company **budget / card**         |
| **Resource Group**       | Logical container holding related resources for one app or lab | **Project folder**                |
| **Individual Resources** | Actual services you build and run (VMs, Storage, Databases)    | **Files/tools inside the folder** |


### Important Rule: You Cannot Create a Resource Group Inside Another Resource Group

In Azure, **nested Resource Groups are not supported**. Resource Groups are strictly **one flat layer**.

**Why Azure designed it this way:**

- It keeps **permissions**, **cost tracking**, and **lifecycle deletion** simple and predictable—deleting one folder deletes its resources cleanly without confusing multi-level folder chains.

**What to do when you want sub-organization:**

- **Naming convention:** Create separate Resource Groups side by side, e.g., `ecommerce-dev-rg`, `ecommerce-test-rg`, `ecommerce-prod-rg`.
- **Tags:** Group related Resource Groups logically using matching tags like `Project : Ecommerce` and `Environment : Dev`.
- **Separate Subscriptions / Management Groups:** Use multiple subscriptions inside Management Groups when a large company needs true multi-layer separation for departments or teams.

---

## 4. Git and GitHub (Quick Deep-Dive &amp; Workflow Review)

Building on **Day 2** (installing Git) and **Day 4** (creating the `multicloud-devops` repository), we revisited how **Git** and **GitHub** work together.

### Git vs. GitHub


| Feature           | **Git**                                                      | **GitHub**                                                                 |
| ----------------- | ------------------------------------------------------------ | -------------------------------------------------------------------------- |
| **What it is**    | Local version control software installed on your PC          | Cloud-hosted web platform for storing Git repositories                     |
| **Where it runs** | On your laptop (offline works fine)                          | On the internet (`github.com`)                                             |
| **Main job**      | Tracks history/snapshots (commits), lets you undo and branch | Backs up code online, enables teamwork, Pull Requests, reviews &amp; CI/CD |


### How Changes Move (The 4 Stages)

```text
Working Directory   ──(git add)──►   Staging Area   ──(git commit)──►   Local Repo   ──(git push)──►   GitHub (Remote)
  (editing files)                  (ready to save)                   (saved snapshot)               (backed up online)
```

### Everyday Terms Explained Simply

- **Repository (Repo):** A project folder whose full history is tracked by Git (e.g., `multicloud-devops`).
- **Commit:** A saved checkpoint/snapshot with a short message describing what changed (like `"Add Day 6 Azure storage notes"`).
- **Branch:** A separate parallel copy of your code where you test new features or notes safely without breaking the `main` branch.
- **Push (\`git push\`):** Uploads your local commits to GitHub.
- **Pull (\`git pull\`):** Downloads the latest changes from GitHub to your laptop (essential when working in a team or from two computers).
- **Clone (\`git clone &lt;url&gt;\`):** Downloads an entire GitHub repository to your laptop for the first time.
- **Pull Request (PR):** A polite request on GitHub asking teammates to review and merge your branch into `main`.
- **\`.gitignore\`:** A special text file listing files Git should skip uploading (such as passwords, `.env` files, API keys, or temporary build files).

> **Cloud Security Habit:** Avoid committing cloud keys, connection strings, passwords, or storage account access keys to GitHub—especially in a public repo. Automated bots scan public GitHub repos continuously for leaked keys.

---

## 5. Locks in Resource Groups (Azure Resource Locks)

**Simple Meaning:** A **Resource Lock** is a **safety padlock** placed on a Subscription, Resource Group, or individual Resource to stop *anyone*—even an **Owner**—from accidentally deleting or modifying something critical.

### Easy Analogy: The Plastic Cover on an Emergency Button

Even if you have full permission in a building, the flip-up safety cover forces you to stop, lift the cover, and think twice before pressing the big red button.

### The Two Types of Azure Resource Locks


| Lock Type                        | Can Read / View? | Can Modify / Edit? | Can Delete? | Best Use Case                                                                                                                         |
| -------------------------------- | ---------------- | ------------------ | ----------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| **CanNotDelete** *(Delete Lock)* | Yes              | Yes                | **No**      | Production databases, virtual networks, or active storage accounts where staff need daily updates without risking accidental deletion |
| **ReadOnly** *(Read-Only Lock)*  | Yes              | **No**             | **No**      | Archived records, completed compliance resources, or frozen production configs that should stay untouched                             |


### Key Rules to Know About Locks

1. **Locks override RBAC permissions:** Even an **Owner** cannot delete a locked resource until they **remove the lock first**.
2. **Who can add or remove locks?** Only roles with lock-management permissions—typically **Owner** or **User Access Administrator** (a **Contributor** can usually create/edit resources, not delete locks).
3. **Locks are inherited downward:** Placing a `CanNotDelete` lock on a **Resource Group** automatically protects *every* resource inside that group.
4. **Watch out with \`ReadOnly\` locks:** A `ReadOnly` lock applies to Azure's management plane (control plane), so it can unexpectedly block certain actions—like listing storage account access keys or restarting a VM—because Azure treats some key/list operations as write-like requests. Test `ReadOnly` locks carefully before placing them on live apps.

### Where to Find Locks in Azure Portal

1. Open your Resource Group (e.g., `vitthal-rg`) or Subscription.
2. In the left sidebar under **Settings**, click **Locks**.
3. Click **\`+ Add\`** → enter a **Lock name** (e.g., `prevent-delete-lock`) → choose **Lock type** (`Delete` / `CanNotDelete` or `Read-only`) → add brief **Notes** explaining why it exists → click **OK**.

---

## 6. Creation of an Azure Storage Account

**What is an Azure Storage Account?** An **Azure Storage Account** is your single **container/hub** in Azure that gives you a unique namespace to store cloud data—unlocking four storage services inside it (**Blob**, **File**, **Table**, and **Queue**).

### Important Naming Rules (Good to Remember)

When you create a Storage Account, Azure checks a few strict rules because the name becomes part of your public web URL (e.g., `https://<accountname>.blob.core.windows.net`):

- **Length:** Between **3 and 24 characters**.
- **Characters:** **Lowercase letters (\`a–z\`) and numbers (\`0–9\`) only**—no capital letters, spaces, hyphens (`-`), or underscores (`_`).
- **Global uniqueness:** The name must be unique across *all* Azure customers worldwide (not just inside your account). For example, `vitthalstorage2026` works much better than `test`.

### Key Choices During Creation (`portal.azure.com` → Storage accounts → `+ Create`)

1. **Subscription &amp; Resource Group:** Pick your active subscription and `vitthal-rg`.
2. **Storage account name:** e.g., `vitthalstoragelab01`.
3. **Region:** Pick a nearby region (such as `Central India`, matching your lab setup).
4. **Performance:**

- **Standard:** HDD/general-purpose storage (cheaper, great for learning, backups, general files, tables, and queues).
- **Premium:** SSD-backed storage (faster, lower latency, higher cost—used for heavy databases or demanding VMs).

1. **Redundancy (how many backup copies Azure keeps):**

- **LRS (Locally-Redundant Storage):** Keeps 3 copies inside a single data center (lowest cost—popular for student/dev labs).
- **ZRS (Zone-Redundant Storage):** Spreads copies across multiple availability zones in the same region.
- **GRS (Geo-Redundant Storage):** Copies data to a secondary distant region for disaster recovery.

1. Click **Review + create** → **Create**.

---

## 7. The 4 Core Azure Storage Services

Inside one Azure Storage Account, you get **four different storage types**—each built for a different kind of data or app task:

### A. Blob Storage (Binary Large Object)

- **Simple Meaning:** Storage for **any format of unstructured data**—files that don't fit neatly into spreadsheet rows and columns.
- **Examples (from class):** **Images, videos, MP3 audio files, CSV files, documents**, plus backups, logs, and static website files (HTML/CSS/JS).
- **How it's organized:** `Storage Account` → **Container** (like a top-level bucket) → **Blobs** (your files).
- **Real-life use:** Storing user profile photos, video uploads, or daily database backups.
- **Access Tiers (Cost Saver):**
- **Hot:** Frequently accessed data (higher storage cost, lower read cost).
- **Cool / Cold:** Infrequently accessed backups/archives (lower storage cost, higher read cost).
- **Archive:** Offline long-term storage (cheapest storage, slowest to retrieve).

### B. File Storage (Azure Files)

- **Simple Meaning:** Fully managed **cloud file shares** that work just like a **shared network folder** on Windows, Linux, or macOS (using standard file-sharing protocols like **SMB** or **NFS**).
- **Examples (from class):** **Config files, PDF files**, shared team documents, or legacy app folders.
- **Helpful Clarification:** Technically, Azure Files *can* store any file format—just like Blob Storage. The *real* difference is **how you organize and connect to it**:
- **Blob Storage** is designed for web/API access (`HTTP/HTTPS`) at massive scale using flat containers.
- **Azure Files** gives you real nested folders and lets multiple computers **mount the exact same shared drive** (e.g., as a `Z:` drive on Windows) so apps or teammates can read/edit shared config files and PDFs directly without rewriting app code.

### C. Table Storage (NoSQL Key-Value / Attribute Store)

- **Simple Meaning:** Fast, lightweight **NoSQL database storage** inside your Storage Account for structured or semi-structured **key-value data** without needing a rigid SQL table design.
- **Example (from class):** Storing user details like `username : user1` (or flexible records where Row 1 has `email` and `phone`, while Row 2 also has `college` and `city`—no strict fixed schema required).
- **How each record (entity) is organized:**
- `PartitionKey` (groups related items together for fast lookup)
- `RowKey` (unique ID within that partition)
- Custom properties (e.g., `username: "user1"`, `role: "student"`)
- **Simple Analogy:** A giant, fast digital dictionary or contact card box where each card can carry whatever label-value pairs you need.

### D. Queue Storage (Message Queues — FIFO)

- **Simple Meaning:** A **waiting line of small text messages** that helps two parts of an application talk to each other **without blocking or crashing** during busy spikes.
- **How FIFO works:** **FIFO = First In, First Out**—just like a coffee shop line where the **first** customer to order is generally served **first**.
- *(Accuracy note: Azure Queue Storage typically delivers messages in roughly FIFO order, though ordering isn't strictly guaranteed in every retry or multi-consumer situation. When strict guaranteed FIFO ordering is essential, apps usually upgrade to Azure Service Bus.)*
- **Examples (from class):**

1. **Order Processing:** During a huge online sale, 10,000 customers click "Buy Now" at once. Instead of overloading the payment/shipping backend, each order drops into a **Queue**—and worker servers pick them up steadily one by one.
2. **Image Processing:** A user uploads a high-res photo. The web app saves the image in **Blob Storage**, drops a short message (`"Resize photo #402"`) into the **Queue**, and immediately responds "Upload complete." A background worker reads the queue and creates thumbnails calmly behind the scenes.

---

### Side-by-Side Comparison of the 4 Storage Services


| Service   | Best Data Type                                     | Organization                      | Analogy                               | Class Example                      |
| --------- | -------------------------------------------------- | --------------------------------- | ------------------------------------- | ---------------------------------- |
| **Blob**  | Any unstructured file (large media, backups, logs) | Containers → Blobs                | Cloud locker / warehouse              | Images, videos, MP3, CSV, docs     |
| **File**  | Shared folder files accessed by OS/apps (SMB/NFS)  | File Shares → Folders → Files     | Shared office network drive (`Z:\`)   | Config files, PDF files            |
| **Table** | Lightweight NoSQL structured key-value data        | Tables → Entities (`Key : Value`) | Digital contact cards / flexible rows | `username : user1`                 |
| **Queue** | Small messages connecting app components (FIFO)    | Queue → Messages                  | Ticket counter / waiting line         | Order processing, image processing |


---

## 8. Quick Revision Summary

- **Changing Role Assignments:** Generally add the new role and remove the old one (or manage access through Entra ID Groups); inherited roles must be changed at their parent scope.
- **Time-Based Access:** Grants temporary, Just-in-Time admin power (like **Entra PIM** or time-limited **SAS tokens**) instead of permanent 24/7 access.
- **Hierarchy:** `Directory → Subscription → Resource Group → Individual Resources`—and you **cannot** nest one Resource Group inside another.
- **Git &amp; GitHub:** Git tracks snapshots locally (`add → commit`); GitHub syncs them online (`push → pull`)—avoid pushing secrets/keys.
- **Resource Locks:** `CanNotDelete` (stops deletion) and `ReadOnly` (stops edits &amp; deletion)—even **Owners** must remove a lock before deleting.
- **Storage Account:** Needs a globally unique, 3–24 char lowercase/number name; **LRS** is a low-cost choice for student labs.
- **4 Storage Services:** **Blob** (any unstructured data), **File** (shared SMB/NFS folders), **Table** (NoSQL key-value), **Queue** (FIFO background task line for order/image processing).

