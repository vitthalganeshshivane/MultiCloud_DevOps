# Day 8 Homework – Azure CLI (RG, Tags, Locks) & Script Automation

**Date:** 30 December 2026 **Topic:** Managing Azure Resource Groups, Tags, and Locks via Azure CLI (`az`) + Automating Multiple Resource Groups with a PowerShell Script **Related Class Note:** Day 8 – Azure CLI Hands-On **Region Used:** `centralindia` **Main Lab Resource Group:** `vitthal-rg` **Local Script Path:** `C:\Users\Dell\Desktop\Dev\MultiCloud_DevOps\Day-08\scripts\create-rgs.ps1`

---

## 1. What Was the Actual Homework?

The instructor assigned **two hands-on tasks** for Day 8:

1. **CLI Task:** Delete a Resource Group (RG), create an RG, update its tags, and apply a Resource Lock—all using the **Azure CLI (`az`)**.
2. **Script Task:** Create multiple Resource Groups automatically using a **script** (PowerShell / Bash).

---

## 2. Before Starting: Sign In & Check Your Subscription

Before running any create or delete command, sign in and confirm you are working in the right Azure subscription (especially important in a shared class subscription):

```powershell
# Sign in to Azure (add --tenant <tenant-id> if your email belongs to multiple directories)
az login

# Verify which account and subscription are active
az account show --output table

# Optional: switch subscription if needed
az account set --subscription "<subscription-name-or-id>"
```

---

## 3. Part 1 – How I Solved the CLI Task (Step-by-Step)

This is the exact **6-step workflow** I followed to complete Part 1:

### Step 1: Delete the existing lock from my Resource Group

**Why first?** My Resource Group (`vitthal-rg`) already had a `CanNotDelete` lock on it. Azure blocks deletion of any locked Resource Group—even if you are an **Owner**—so the lock must be removed before deleting the group.

```powershell
# Check existing locks on the Resource Group to get the exact lock name
az group lock list --resource-group vitthal-rg --output table

# Remove the lock (replace <lock-name> with the name shown above, e.g., rg-delete-lock)
az group lock delete --name <lock-name> --resource-group vitthal-rg
```

*(Note: Adding or deleting locks typically requires the Owner or User Access Administrator role—a regular Contributor cannot manage locks.)*

---

### Step 2: Delete the Resource Group using Azure CLI

**Why?** With the lock removed, I could safely test deleting my lab Resource Group from the terminal.

```powershell
# List Resource Groups first to double-check the exact name
az group list --output table

# Delete the Resource Group (--yes skips the confirmation prompt)
az group delete --name vitthal-rg --yes
```

> **Safety reminder:** Deleting a Resource Group is permanent and removes everything inside it. Always double-check the name before adding `--yes`. (Add `--no-wait` if you want the terminal prompt back right away while deletion runs in the background.)

---

### Step 3: Recreate the Resource Group with the same name

**Why?** To practice creating a Resource Group cleanly from scratch via CLI in the `centralindia` region.

```powershell
az group create --name vitthal-rg --location centralindia
```

*(You can also pass `--tags owner=vitthal env=dev` directly inside `az group create`, though I added/updated them separately in Step 4 to specifically practice updating tags.)*

---

### Step 4: Update the Resource Group and add `owner` and `env` tags

**Why?** Tags help identify **who owns** a Resource Group and **what environment** it belongs to—super useful for tracking costs and keeping a shared class subscription tidy.

```powershell
# 1. Grab the full Resource ID of vitthal-rg automatically
$rgId = az group show --name vitthal-rg --query id --output tsv

# 2. Add/update tags safely using --operation Merge
az tag update --resource-id "$rgId" --operation Merge --tags owner=vitthal env=dev

# 3. Verify the tags were saved
az tag list --resource-id "$rgId"
```

**Good to remember:**

- Always use **`az tag update --operation Merge`** when updating tags—using `az tag create --resource-id` replaces *all* existing tags instead of merging them.
- Tag keys are **case-sensitive** in display (`owner` and `Owner` appear as two separate keys).

---

### Step 5: Apply a Resource Lock to the Resource Group

**Why?** A **`CanNotDelete`** lock lets people view and update the Resource Group normally, while blocking accidental deletion.

```powershell
# Add a delete lock
az group lock create `
  --name rg-delete-lock `
  --resource-group vitthal-rg `
  --lock-type CanNotDelete `
  --notes "Prevent accidental deletion"

# Verify the lock is active
az group lock list --resource-group vitthal-rg --output table
```

*(If pasting into Windows PowerShell on one line, remove the backticks `` ` `` and keep everything on a single line.)*

---

### Step 6: Verify the lock by trying to delete the Resource Group

**Why?** To prove the lock actually works instead of just assuming it does.

```powershell
az group delete --name vitthal-rg --yes
```

**Expected result:** Azure **blocks** the delete and prints an **HTTP 409 (`ScopeLocked`)** error telling you the scope is locked and the lock must be removed first—confirming the protection is active even for an Owner!

---

## 4. Part 2 – Creating Multiple Resource Groups Using a Script

### First Attempt (What Happened)

I saved `create-rgs.ps1` inside: `C:\Users\Dell\Desktop\Dev\MultiCloud_DevOps\Day-08\scripts\`

Running `.\create-rgs.ps1` succeeded and created three Resource Groups in `centralindia` (on subscription `3fe6c565-c62e-4d89-93e0-1b3f85a939fd`) with tags `owner=vitthal` and `env=dev`:

- `rg-dev-app` (`Succeeded`)
- `rg-dev-db` (`Succeeded`)
- `rg-dev-net` (`Succeeded`)

### Why I Adjusted the Script (Shared Subscription Naming)

When the final `az group list` printed all groups in the subscription, I saw it is a **shared class subscription** where classmates name their Resource Groups with their own name prefix (for example, `pratibha-rg-1`, `pratibha-rg-2`, etc.). Generic names like `rg-dev-app` make it hard to tell whose groups they are—so the clean fix is to remove those three generic groups and create named ones (`vitthal-rg-1`, `vitthal-rg-2`, `vitthal-rg-3`).

### Cleanup: Delete the 3 Generic Resource Groups One by One

*(Leaves `vitthal-rg` and everyone else's Resource Groups untouched.)*

```powershell
az group delete --name rg-dev-app --yes
az group delete --name rg-dev-db --yes
az group delete --name rg-dev-net --yes

# Confirm all three are gone (prints nothing once deleted)
az group list --query "[?starts_with(name,'rg-dev-')].name" --output tsv
```

### Updated PowerShell Script (`create-rgs.ps1`)

Creates `vitthal-rg-1`, `vitthal-rg-2`, and `vitthal-rg-3` using a loop (`1..$count`), prints compact tables, and filters the final summary to only `vitthal-*` Resource Groups:

```powershell
$ErrorActionPreference = "Stop"

$location = "centralindia"
$owner = "vitthal"
$envName = "dev"
$prefix = "vitthal-rg"
$count = 3  # Change this number to create more (e.g., 5 creates vitthal-rg-1 to vitthal-rg-5)

foreach ($i in 1..$count) {
    $rg = "$prefix-$i"
    Write-Host "Creating resource group: $rg in $location..."
    az group create `
        --name $rg `
        --location $location `
        --tags "owner=$owner" "env=$envName" `
        --output table

    if ($LASTEXITCODE -ne 0) {
        throw "Failed to create resource group: $rg"
    }
}

Write-Host "`nYour resource groups:"
az group list `
    --query "[?starts_with(name,'vitthal-')].{Name:name,Location:location,Status:properties.provisioningState}" `
    --output table
```

**How to run it:**

```powershell
.\create-rgs.ps1

# If Windows PowerShell blocks script execution:
powershell -ExecutionPolicy Bypass -File .\create-rgs.ps1
```

*(Quick tip: Make sure there are no trailing spaces after any backtick `` ` `` when saving in VS Code.)*

**Optional Bash Equivalent (`create-rgs.sh`, for Git Bash / WSL / Cloud Shell):**

```bash
#!/usr/bin/env bash
set -euo pipefail

LOCATION="centralindia"
OWNER="Vitthal"
ENV_NAME="dev"
PREFIX="vitthal-rg"
COUNT=3

for i in $(seq 1 "$COUNT"); do
  RG="${PREFIX}-${i}"
  echo "Creating resource group: $RG in $LOCATION..."
  az group create \
    --name "$RG" \
    --location "$LOCATION" \
    --tags "owner=$OWNER" "env=$ENV_NAME" \
    --output table
done

echo
echo "Your resource groups:"
az group list \
  --query "[?starts_with(name,'vitthal-')].{Name:name,Location:location,Status:properties.provisioningState}" \
  --output table
```

---

## 5. Quick Recap Table

| Step  | What I Did                       | Main Command                                                   | Why It Matters                                      |
| ----- | -------------------------------- | -------------------------------------------------------------- | --------------------------------------------------- |
| **1** | Removed existing lock            | `az group lock delete`                                         | Locks block deletion even for Owners                |
| **2** | Deleted the Resource Group       | `az group delete --name vitthal-rg --yes`                      | Practices irreversible CLI cleanup safely           |
| **3** | Recreated same RG                | `az group create --name vitthal-rg --location centralindia`    | Rebuilds the RG cleanly from terminal               |
| **4** | Added/updated `owner` & `env` tags | `az tag update --operation Merge --tags owner=vitthal env=dev` | Adds metadata without wiping existing tags          |
| **5** | Applied `CanNotDelete` lock      | `az group lock create --lock-type CanNotDelete`                | Protects the RG from accidental deletion            |
| **6** | Tested deleting while locked     | `az group delete --name vitthal-rg --yes`                      | Expect `ScopeLocked` (HTTP 409) proof               |
| **7** | Scripted multiple RGs            | `.\create-rgs.ps1`                                             | Automates creating `vitthal-rg-1` to `vitthal-rg-3` |

---

## 6. Key Lessons Learned

- **Locks override permissions:** Always remove the lock (`az group lock delete`) before deleting a Resource Group, and verify protection by re-running delete to see `ScopeLocked`.
- **Merge, don't overwrite tags:** Use `az tag update --operation Merge` so you never accidentally delete existing tags.
- **Name resources clearly in shared subscriptions:** Prefix groups with your name (`vitthal-rg-1`, `vitthal-rg-2`, `vitthal-rg-3`) so teammates and instructors can instantly identify your work.
- **Check `$LASTEXITCODE` in PowerShell:** External CLI errors (`az`) don't always trigger PowerShell `Stop` automatically unless you check `$LASTEXITCODE -ne 0`.
