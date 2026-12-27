# Day 2 – Development Environment Setup and Installation

# Day 2 – Development Environment Setup and Installation

**Date:** 21 December 2026 **Goal:** Set up a clean local workspace on Windows with the essential tools needed to write code, track changes, and talk to all three major cloud providers (Azure, Google Cloud, and AWS) directly from the terminal.

---

## 1. Tools Required to Install (The Starter Kit)

Before working on cloud and DevOps projects, you need a few core tools installed on your laptop. Think of this like setting up a mechanic's workbench before working on a car:


| Tool                              | What It Is (Simple Meaning)                          | Why We Need It                                                                                   |
| --------------------------------- | ---------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| **OneDrive**                      | Cloud file storage built into Windows (by Microsoft) | Automatically backs up and syncs your notes, configs, and project folders across devices         |
| **Visual Studio Code (VS Code)**  | Free, lightweight code editor                        | Where you write code, edit YAML/JSON/Terraform files, browse folders, and run terminal commands  |
| **Git**                           | Version control system                               | Tracks every change in your files, lets you undo mistakes, and connects your laptop to GitHub    |
| **Python**                        | Beginner-friendly programming language               | Used heavily in automation, scripting, DevOps tools, and cloud SDKs                              |
| **winget**                        | Windows Package Manager (built into Windows 10/11)   | Installs, searches, and updates apps from the command line without downloading random installers |
| **Azure CLI (\`az\`)**            | Command-line tool for Microsoft Azure                | Lets you create and manage Azure resources by typing commands instead of clicking in the browser |
| **Google Cloud SDK (\`gcloud\`)** | Command-line toolkit for Google Cloud Platform (GCP) | Lets you manage GCP services and projects from the terminal                                      |
| **AWS CLI (\`aws\`)**             | Command-line tool for Amazon Web Services (AWS)      | Lets you control AWS services using commands and automation scripts                              |


> **CLI vs. GUI (Quick Tip):**
>
> - **GUI (Graphical User Interface):** Clicking buttons inside a website or app (like the Azure Portal). Easy when learning.
>
> - **CLI (Command-Line Interface):** Typing text commands inside a terminal (like PowerShell or Command Prompt). Faster, repeatable, and essential for automation in DevOps.
>
> - **SDK (Software Development Kit):** A bundle of tools, libraries, and often a CLI that helps developers build and talk to a specific platform (like Google Cloud SDK).

---

## 2. Using OneDrive

**What is OneDrive?** OneDrive is Microsoft's cloud storage service. Any file you save inside your OneDrive folder on your PC is automatically copied (synced) to Microsoft's cloud servers over the internet.

**Why use it for learning?**

- **Automatic Backup:** If your laptop crashes or gets formatted, your class notes and scripts stay safe online.
- **Access Anywhere:** You can open the same folder from another laptop, phone, or web browser.
- **Clean Organization:** Keeping one dedicated root folder keeps all course material together.

> **Heads-up for later projects:** OneDrive is great for notes, scripts, and small practice folders. Once you start working with very large Git repositories or folders containing thousands of dependencies (like `node_modules` or heavy Python virtual environments), syncing can slow down or cause file-lock conflicts—at that point, keep active heavy repos outside OneDrive and rely on Git + GitHub for backup instead.

---

## 3. Creating Your Project Folder &amp; Opening It in VS Code

1. Open **File Explorer** and go to your **OneDrive** folder.
2. Create a new folder named: `multicloud-devops` (all lowercase, hyphen instead of spaces—this avoids bugs in terminal commands later).
3. **Open it in VS Code** using either method:

- **Option A (From VS Code):** Open VS Code → click **File → Open Folder...** → select `multicloud-devops` → click **Select Folder**.
- **Option B (From Terminal):** Open Terminal inside `multicloud-devops` and run:

```powershell
     code .
```

*(The \`.\` dot means "open the current folder right here.")*

---

## 4. VS Code Features, Buttons, Menus &amp; Navigation

VS Code is split into clear zones so you don't have to hunt for buttons:

### Left Vertical Strip — Activity Bar

- **Explorer** (two-page icon): Shows your folders and files (like `multicloud-devops`). Click to create files/folders or open them.
- **Search** (magnifying glass): Searches text across *every* file in your project at once.
- **Source Control** (branch icon): Visual panel for Git—shows modified files, lets you stage, commit, and push to GitHub.
- **Run and Debug** (play + bug icon): Runs your code line-by-line to catch bugs.
- **Extensions** (four-squares icon): Marketplace to add extra superpowers (e.g., Python, Azure Tools, GitLens, YAML, Docker).

### Main Workspace &amp; Bottom Area

- **Editor Area (Center):** The tabs where you read and edit your files. You can split it side-by-side.
- **Panel / Integrated Terminal (Bottom):** Click **Terminal → New Terminal** (or press \` `Ctrl +`  \`\`). Lets you run PowerShell, Command Prompt, Git Bash, or WSL without leaving VS Code.
- **Status Bar (Very Bottom Strip):** Shows your current Git branch, errors/warnings count, file encoding, and selected Python interpreter.

### Top Menu &amp; Must-Know Shortcuts

- **Top Menu Bar:** `File`, `Edit`, `Selection`, `View`, `Go`, `Run`, `Terminal`, `Help`.
- **Command Palette (\`Ctrl + Shift + P\`):** The most powerful shortcut in VS Code. Type any action (e.g., "Format Document", "Open Settings", "Git: Clone") and run it instantly.
- **Quick Open File (\`Ctrl + P\`):** Jump to any file in your folder just by typing part of its name.
- **Toggle Sidebar (\`Ctrl + B\`):** Hides/shows the left file tree for extra screen space.
- **Save (\`Ctrl + S\`) / Toggle Auto Save:** Turn on `File → Auto Save` so you never lose edits.

---

## 5. Downloading and Installing Git

**What is Git?** Git is a **version control system**. Imagine writing a long assignment and saving copies called `final.docx`, `final_v2.docx`, `final_really_final.docx`. Git solves that cleanly: it takes snapshots (**commits**) of your project over time so you can always see what changed, who changed it, and roll back if something breaks.

*(Note: Git is the tool installed on your laptop. GitHub is the website where you store your Git repositories online and collaborate with others.)*

**How to install on Windows:**

- **Website method:** Download from `https://git-scm.com/downloads` → run the installer with default recommended options (make sure **Git Bash** and **Add to PATH** are enabled).
- **Or using winget:**

```powershell
  winget install --id Git.Git -e --source winget
```

- **Verify installation (open a new terminal):**

```powershell
  git --version
```

---

## 6. Installing Tools with `winget` (Windows Package Manager)

**What is \`winget\`?** `winget` is Microsoft's official command-line app installer for Windows (similar to `apt` on Ubuntu Linux or `brew` on macOS). Instead of searching Google, clicking shady download links, and clicking "Next → Next → Finish," you type one command.

**Common \`winget\` flags explained:**

- `search <name>`: Looks up available apps matching that name.
- `show --id <id>`: Displays full info (publisher, version, description) about a specific package before installing it.
- `install --id <id>`: Downloads and installs the package.
- `-e` or `--exact`: Matches the exact package ID (including capitalization) so `winget` picks the right app and avoids ambiguity.
- `--version` (after installing a tool): Asks the installed tool to print its version number—the easiest way to prove it installed properly and is reachable in your terminal!

---

## 7. Exact Commands from Class &amp; Verification

> **Important Rule:** After installing *any* tool with `winget`, **close and reopen your terminal** (or restart VS Code) so Windows refreshes your **PATH** environment variable. Otherwise, Windows may say `'az' is not recognized` even though the install succeeded.

### A. Python

1. **Search available Python versions:**

```powershell
   winget search Python.Python
```

1. **Inspect details before installing:**

In class we noted `winget show --id python`. Note that `winget` usually requires a full versioned Package ID (such as `Python.Python.3.13` or whichever latest version `search` shows) when using `--id`:

```powershell
   winget show --id Python.Python.3.13
```

1. **Install Python:**

```powershell
   winget install -e --id Python.Python.3.13
```

1. **Verify installation:**

```powershell
   python --version
```

*(If typing \`python\` opens the Microsoft Store instead of printing a version, go to Windows Settings → Apps → Advanced app settings → App execution aliases and turn OFF \`python.exe\` and \`python3.exe\`.)*

### B. Microsoft Azure CLI (`az`)

- **What it does:** Connects your terminal directly to your Azure account, subscriptions, resource groups, VMs, and IAM settings.

```powershell
winget install --exact --id Microsoft.AzureCLI
```

**Verify:**

```powershell
az --version
```

### C. Google Cloud SDK (`gcloud`)

- **What it does:** Installs the Google Cloud CLI tools and libraries to control GCP projects, Compute Engine, Cloud Storage, IAM, and more.

```powershell
winget install --exact --id Google.CloudSDK
```

**Verify:**

```powershell
gcloud --version
```

### D. AWS CLI (`aws`)

- **What it does:** Gives you full terminal access to Amazon Web Services (EC2, S3, IAM, Lambda, etc.) directly from PowerShell or Command Prompt.

```powershell
winget install --exact --id Amazon.AWSCLI
```

**Verify:**

```powershell
aws --version
```

---

## 8. Quick Troubleshooting Checklist


| Problem                                      | Simple Reason                                       | Quick Fix                                                          |
| -------------------------------------------- | --------------------------------------------------- | ------------------------------------------------------------------ |
| `command not recognized` right after install | Old terminal window doesn't know the updated `PATH` | Close and reopen Terminal / VS Code                                |
| `python` opens Microsoft Store               | Windows Store shortcut alias is taking priority     | Turn off `python.exe` / `python3.exe` in **App execution aliases** |
| `winget` finds multiple matches              | Search term was too short                           | Pass `-e --id <Exact.Package.ID>` from `winget search`             |
| Folder path has issues in scripts            | Spaces in folder names split commands               | Always name folders like `multicloud-devops` (no spaces)           |


---

## 9. Quick Revision Summary

- **OneDrive** keeps your learning folder backed up; **\`multicloud-devops\`** is your main workspace.
- **VS Code** is your cockpit (Explorer, Search, Git, Extensions, Integrated Terminal).
- **Git** tracks file history locally; **GitHub** stores it online.
- **\`winget\`** installs **Python**, **Azure CLI (\`az\`)**, **Google Cloud SDK (\`gcloud\`)**, and **AWS CLI (\`aws\`)** cleanly—and `--version` proves each one works.

