# Day 8 – Azure CLI Hands-On: Login, Resource Groups, Resource Locks, Tags & Automation Scripts

**Date:** 30 December 2026 **Goal:** Operate Azure directly from the terminal using the **Azure CLI (`az`)**—signing into a specific tenant, inspecting subscriptions, listing/creating/deleting Resource Groups, testing Resource Locks against deletion, adding and safely updating Tags, and writing reusable scripts to create multiple Resource Groups automatically.

---

## 1. Using Azure CLI (`az`) — CLI Scripting vs. IaC

**Simple Meaning:** Instead of clicking buttons inside `portal.azure.com`, the **Azure CLI (`az`)** lets you control Azure using short text commands from PowerShell, Command Prompt, Bash (WSL/Linux), or Azure Cloud Shell. Just like Portal clicks, every `az` command goes straight through **Azure Resource Manager (ARM)**.

**Helpful Interview Clarification (Class Note: "Using CLI (IaC)"):** Your notebook labeled CLI as `(IaC)`, which is very common in day-to-day class shorthand because CLI commands automate cloud tasks instead of manual clicking. In interviews, it helps to know the subtle distinction:

| Approach                   | Style           | Examples                                          | How It Works                                                                                                         |
| -------------------------- | --------------- | ------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| **CLI Commands / Scripts** | **Imperative**  | Azure CLI (`az`), PowerShell (`Az`), Bash scripts | You tell Azure **step-by-step actions** to run in order (*"create RG, wait, apply lock, add tags"*).                 |
| **IaC Templates**          | **Declarative** | Bicep, ARM Templates, Terraform                   | You describe the **final desired state** (*"this RG with these tags should exist"*), and the tool handles the steps. |

---

## 2. Logging In & Checking Your Account

### A. Sign In to a Specific Tenant: `az login --tenant <tenant-id>`

```powershell
az login --tenant <your-tenant-id>
```

- **What it does:** Starts an interactive sign-in and connects your CLI session to a **specific Microsoft Entra ID tenant** (handy when your email belongs to more than one organization or directory).
- **What `--tenant` accepts:** Either the tenant's **Object ID (GUID)** (e.g., `00000000-0000-0000-0000-000000000000`) or its **`.onmicrosoft.com` domain** name.
- **How sign-in opens (Azure CLI v2.61.0+):**
  - On **Windows 10/11**, `az login` uses **Web Account Manager (WAM)** by default (an OS authentication broker). To switch back to a normal browser prompt:

    ```powershell
    az account clear
    az config set core.enable_broker_on_windows=false
    az login
    ```

  - On **Linux/macOS** (or when no browser opens), it uses browser authorization code flow or falls back to **device code flow** (`https://aka.ms/devicelogin`).
- **Subscription selector note:** Beginning with v2.61.0, interactive `az login` shows a subscription picker (`core.login_experience_v2`). In some environments using `--tenant`, you may need `az config set core.login_experience_v2=off` first (and `on` later to re-enable).
- **Important 2025/2026 MFA Rule:** Starting **September 2025**, Microsoft requires **MFA** for Microsoft Entra ID **user identities** on Azure CLI and other command-line tools. That means `az login --user ... --password ...` breaks for MFA-protected user accounts in scripts—for automation/CI/CD, use a **Service Principal** (`az login --service-principal`, ideally with certificate or OIDC Workload Identity Federation) or a **Managed Identity** (`az login --identity`).

### B. Verify Active Subscription: `az account show`

```powershell
az account show
```

- **Simple Meaning:** Shows *who* you are logged in as and *which* Azure Subscription your next commands will target (`id`, `name`, `tenantId`, `user`, `state`).
- **Easy Analogy:** Checking the top of your receipt to confirm you picked the right wallet/card before buying anything.

**Handy companion commands:**

| Command                                        | What It Does                                         |
| ---------------------------------------------- | ---------------------------------------------------- |
| `az account list --output table`               | Lists all subscriptions you can access               |
| `az account set --subscription "<name-or-id>"` | Switches your active default subscription            |
| `az account get-access-token`                  | Prints the current Bearer access token for API calls |
| `az account clear`                             | Clears locally cached subscriptions/accounts         |

---

## 3. Listing & Deleting Resource Groups

### A. List Resource Groups: `az group list`

```powershell
az group list
az group list --output table
```

- **What it does:** Displays every Resource Group inside your currently active subscription.
- **Common `--output` (`-o`) formats:**
  - `json` *(default)*: Full structured details—great for scripts/tools parsing everything.
  - `table`: Clean ASCII columns for human reading (note: hides nested objects and fields like `id`/`type`/`etag`).
  - `tsv`: Plain tab-separated values without quotes or headers—ideal for saving values into script variables with `--query`.
  - `yaml`: Human-readable alternative to JSON.
  - `none`: Prints nothing except warnings/errors (useful when hiding secrets or only checking success).

### B. Delete a Resource Group: `az group delete --name <rg-name>`

```powershell
az group delete --name <rg-name>
```

- **Warning:** Deleting a Resource Group is **irreversible** and deletes **every resource inside it** (VMs, Storage Accounts, Databases, etc.)—always check `az account show` and the RG name first!
- **Useful flags:**
  - `--yes` (`-y`): Skips the `"Are you sure you want to perform this operation? (y/n)"` prompt (needed in automated scripts).
  - `--no-wait`: Starts deletion in the background and returns control to your terminal right away instead of waiting minutes for resources to finish deleting.
  - `--force-deletion-types Microsoft.Compute/virtualMachines`: Helps force-delete specific supported resource types (like VMs) alongside the group.

*(Bonus helpful commands not on the page: `az group show --name vitthal-rg` prints full details for one RG, and `az config set defaults.group=vitthal-rg` saves a local default RG so you don't repeat `--resource-group` every time.)*

---

## 4. Testing Deletion With a Resource Lock

In class, we tested what happens when you put a **Resource Lock** (from Day 6) on a Resource Group and then try deleting it via CLI:

### Step 1: Add a `CanNotDelete` Lock to the Resource Group

```powershell
az group lock create --name prevent-delete-lock --resource-group vitthal-rg --lock-type CanNotDelete --notes "Class Day 8 lock test"
```

*(You can also use the broader command `az lock create --name prevent-delete-lock --resource-group vitthal-rg --lock-type CanNotDelete`—`az group lock` is dedicated to Resource Group locks, while `az lock` works at Subscription, RG, or individual Resource scopes.)*

**Who can create or delete locks?** Built-in roles with `Microsoft.Authorization/*` or `Microsoft.Authorization/locks/*` permissions—typically **Owner** or **User Access Administrator** (or a custom role with that action). A regular **Contributor** cannot create or delete locks.

### Step 2: Inspect Existing Locks

```powershell
az group lock list --resource-group vitthal-rg --output table
```

### Step 3: Try Deleting the Locked Resource Group

```powershell
az group delete --name vitthal-rg --yes
```

- **What happens:** Azure **blocks** the deletion (even if you are an **Owner**) and returns an **HTTP 409 `ScopeLocked`** error similar to:

  ```text
  (ScopeLocked) The scope '/subscriptions/.../resourceGroups/vitthal-rg' cannot perform delete operation
  because following scope(s) are locked: '/subscriptions/.../resourceGroups/vitthal-rg'.
  Please remove the lock and try again.
  ```

### Step 4: Remove the Lock, Then Delete (Only When You Really Mean To)

```powershell
az group lock delete --name prevent-delete-lock --resource-group vitthal-rg
az group delete --name vitthal-rg --yes
```

---

## 5. Creating a Resource Group Through CLI

**Class Command:**

```powershell
az group create --name vitthal-rg --location centralindia --tags owner=vitthal env=dev
```

*(Note: Handwritten note reads `vittha-rg`—using `vitthal-rg` to match your Day 5 & Day 7 lab naming.)*

### Breaking Down Every Flag

| Flag                | Meaning                                                                                                   | Example                 |
| ------------------- | --------------------------------------------------------------------------------------------------------- | ----------------------- |
| `--name` (`-n`)     | Name of the Resource Group (unique within that subscription)                                              | `vitthal-rg`            |
| `--location` (`-l`) | Azure region that stores the RG's metadata                                                                | `centralindia`          |
| `--tags`            | Space-separated `key=value` metadata labels (quote values with spaces, e.g., `"Cost Center"="Cloud Lab"`) | `owner=vitthal env=dev` |

- **Check valid region names:** Run `az account list-locations --output table` to see exact short names like `centralindia`, `southindia`, `eastus`.
- **Safe to re-run (metadata check):** Re-running `az group create` with the same name updates tags/properties on the existing RG instead of making a duplicate.

---

## 6. Adding, Updating, Listing & Deleting Tags

**Class Command:**

```powershell
az tag create --resource-id "<resource-id>" --tags APP=webapp Owner=Vitthal Environment=dev
```

### How to Get `<resource-id>` Automatically (Don't Copy-Paste Manually!)

- **In PowerShell (Windows):**

  ```powershell
  $rgId = az group show --name vitthal-rg --query id --output tsv
  az tag create --resource-id $rgId --tags App=webapp Owner=Vitthal Environment=dev
  ```

- **In Bash (WSL / Linux / Cloud Shell):**

  ```bash
  rgId=$(az group show --name vitthal-rg --query id --output tsv)
  az tag create --resource-id "$rgId" --tags App=webapp Owner=Vitthal Environment=dev
  ```

### HUGE Pitfall: `az tag create` vs. `az tag update`

According to Microsoft Learn, **`az tag create --resource-id` acts like `tag init`—it REPLACES the entire tag set on that resource, RG, or subscription!** Any previous tag not included in the command gets wiped out!

| Command                                                           | Behavior                                                              | When to Use                                         |
| ----------------------------------------------------------------- | --------------------------------------------------------------------- | --------------------------------------------------- |
| `az tag create --resource-id <id> --tags K=V`                     | **Replaces ALL existing tags** (deletes omitted tags)                 | Initial tagging or resetting all tags intentionally |
| `az tag update --resource-id <id> --operation Merge --tags K=V`   | **Adds new tags & updates matching keys** while keeping existing tags | **Safest everyday choice** when adding/editing tags |
| `az tag update --resource-id <id> --operation Replace --tags K=V` | **Replaces ALL existing tags**                                        | Explicit full reset                                 |
| `az tag update --resource-id <id> --operation Delete --tags K=V`  | **Deletes only the specified tag(s)**                                 | Removing outdated tags selectively                  |
| `az tag list --resource-id <id>`                                  | Lists all tags attached to that entity                                | Verifying applied tags                              |
| `az tag delete --resource-id <id>`                                | Deletes **all** tags on that entity                                   | Clearing every tag                                  |

*(Remember: Each resource, RG, or subscription supports up to 50 tags directly, and tags on a Resource Group do not automatically inherit to resources inside it unless enforced via Azure Policy.)*

---

## 7. Homework (Complete Step-by-Step Solution Guide)

### Task 1: Delete RG, Create RG, Update Tags & Apply Lock Using CLI

Run these in **PowerShell** (or Bash—replace `$rgId` syntax as shown above):

```powershell
# 0. Verify active tenant & subscription
az login --tenant "<your-tenant-id>"
az account show --query "{Name:name, Id:id, Tenant:tenantId}" --output table

# 1. Create Resource Group with initial tags
az group create --name vitthal-day8-rg --location centralindia --tags Owner=Vitthal Environment=dev

# 2. Grab its Resource ID dynamically
$rgId = az group show --name vitthal-day8-rg --query id --output tsv

# 3. Safely ADD / UPDATE tags without wiping existing ones (Merge)
az tag update --resource-id $rgId --operation Merge --tags App=webapp Purpose=TestLab Environment=staging
az tag list --resource-id $rgId

# 4. Apply a CanNotDelete lock
az group lock create --name prevent-delete --resource-group vitthal-day8-rg --lock-type CanNotDelete --notes "Protect lab RG"
az group lock list --resource-group vitthal-day8-rg --output table

# 5. Test deleting while locked (expect ScopeLocked error!)
az group delete --name vitthal-day8-rg --yes

# 6. Remove lock and delete the RG cleanly
az group lock delete --name prevent-delete --resource-group vitthal-day8-rg
az group delete --name vitthal-day8-rg --yes
```

### Task 2: Create Multiple Resource Groups Using a Script

**Option A — PowerShell Script (`create-rgs.ps1`)**

```powershell
$ErrorActionPreference = "Stop"

$location = "centralindia"
$owner = "Vitthal"

$resourceGroups = @(
    @{ Name = "vitthal-dev-rg";  Env = "dev";  App = "webapp" },
    @{ Name = "vitthal-test-rg"; Env = "test"; App = "webapp" },
    @{ Name = "vitthal-prod-rg"; Env = "prod"; App = "webapp" }
)

Write-Host "Checking active Azure subscription..."
az account show --query "{Subscription:name, Id:id}" --output table
if ($LASTEXITCODE -ne 0) {
    throw "Not logged in. Run 'az login' first."
}

foreach ($rg in $resourceGroups) {
    Write-Host "Creating/updating $($rg.Name) in $location..."
    az group create `
        --name $rg.Name `
        --location $location `
        --tags Owner=$owner Environment=$($rg.Env) App=$($rg.App) `
        --output none

    if ($LASTEXITCODE -ne 0) {
        throw "Failed to create resource group: $($rg.Name)"
    }
}

Write-Host "Done! Current resource groups:"
az group list --query "[?starts_with(name, 'vitthal-')].{Name:name, Location:location, Env:tags.Environment}" --output table
```

**Option B — Bash Script (`create-rgs.sh`, for WSL2 / Linux / Cloud Shell)**

```bash
#!/usr/bin/env bash
set -euo pipefail

LOCATION="centralindia"
OWNER="Vitthal"
GROUPS=("vitthal-dev-rg:dev" "vitthal-test-rg:test" "vitthal-prod-rg:prod")

echo "Checking active Azure subscription..."
az account show --query "{Subscription:name, Id:id}" --output table

for entry in "${GROUPS[@]}"; do
  NAME="${entry%%:*}"
  ENV="${entry##*:}"
  echo "Creating/updating ${NAME} in ${LOCATION}..."
  az group create \
    --name "$NAME" \
    --location "$LOCATION" \
    --tags Owner="$OWNER" Environment="$ENV" App="webapp" \
    --output none
done

echo "Done! Current resource groups:"
az group list --query "[?starts_with(name, 'vitthal-')].{Name:name, Location:location, Env:tags.Environment}" --output table
```

*(Run in Bash with `chmod +x create-rgs.sh && ./create-rgs.sh`, or in PowerShell with `.\create-rgs.ps1`.)*

---

## 8. Quick Revision Summary

- **CLI vs. IaC:** `az` scripts are **imperative** (step-by-step commands); Bicep/ARM/Terraform are **declarative** (desired end state).
- **Login & Context:** Always start with `az login --tenant <id>` (if multi-tenant) and verify with `az account show` before deleting anything. Use **Service Principals** or **Managed Identities** for scripts/CI/CD (MFA enforced on user CLI sign-ins since Sept 2025).
- **Output Formats:** `--output table` for humans, `--output json` (default) for tools, `--output tsv` + `--query` for storing values into script variables, `--output none` to hide sensitive data.
- **Delete & Locks:** `az group delete` is irreversible; a `CanNotDelete` or `ReadOnly` lock triggers **`ScopeLocked` (HTTP 409)** even for an `Owner` until removed via `az group lock delete`.
- **Tagging Trap:** `az tag create --resource-id` **replaces ALL existing tags**—use **`az tag update --operation Merge`** when adding or changing tags safely.
