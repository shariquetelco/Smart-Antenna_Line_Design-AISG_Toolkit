# GitHub Setup Guide for Beginners

This guide will walk you through setting up your Smart-AntennaLine-Toolkit project on GitHub from scratch, even if you've never used Git or GitHub before.

## Part 1: Prerequisites

### Install Git on Windows

1. Download Git from: https://git-scm.com/download/win
2. Run the installer
3. Use default settings (just keep clicking Next)
4. Once installed, verify by opening Command Prompt and typing:
   ```
   git --version
   ```

### Create a GitHub Account

1. Go to https://github.com
2. Click "Sign up"
3. Follow the registration process
4. Verify your email address

## Part 2: Create Your Repository on GitHub

**Important: Do NOT fork or clone existing repositories. We're creating a brand new original project.**

1. Log in to GitHub
2. Click the "+" icon in the top right corner
3. Select "New repository"

**Repository Settings:**
- **Repository name:** `Smart-AntennaLine-Toolkit`
- **Description:** A professional MATLAB-based antenna line design, analysis, and simulation toolkit
- **Visibility:** Public
- **DO NOT check** "Add a README file"
- **DO NOT check** "Add .gitignore"
- **DO NOT check** "Choose a license"
- Click "Create repository"

GitHub will show you a page with setup instructions. **Keep this page open** - we'll use it in the next steps.

## Part 3: Prepare Your Local Folder

### Step 1: Create the Project Folder

1. Open File Explorer
2. Navigate to `C:\Shariq\matlab\antenna`
3. Create a new folder called `Smart-AntennaLine-Toolkit`
4. Copy all the project files you received into this folder:
   - `README.md`
   - `docs` folder (with all .md files)
   - `matlab` folder (with all .m files)
   - `examples` folder (with all example scripts)
   - `models` folder
   - `assets` folder
   - `data` folder

Your folder structure should look like this:
```
C:\Shariq\matlab\antenna\Smart-AntennaLine-Toolkit\
├── README.md
├── docs\
│   ├── antenna_fundamentals.md
│   ├── transmission_lines.md
│   ├── antenna_line_design.md
│   ├── ret_system_basics.md
│   └── project_overview.md
├── matlab\
│   ├── antennaLineDesigner.m
│   ├── transmissionLineModel.m
│   ├── impedanceMatcher.m
│   ├── retSimulator.m
│   └── antennaPatternPlotter.m
├── examples\
│   ├── simple_dipole_example.m
│   ├── coax_line_example.m
│   └── ret_basic_simulation.m
├── models\
├── assets\
└── data\
```

## Part 4: Initialize Git and Upload to GitHub

### Step 1: Open Command Prompt in Your Project Folder

1. Open File Explorer
2. Navigate to: `C:\Shariq\matlab\antenna\Smart-AntennaLine-Toolkit`
3. Click in the address bar at the top
4. Type `cmd` and press Enter
5. A Command Prompt window will open in this folder

### Step 2: Initialize Git Repository

In the Command Prompt, type these commands one by one:

```bash
git init
```

This creates a new Git repository in your folder.

### Step 3: Add All Files

```bash
git add .
```

This stages all your files for commit. The dot (.) means "everything in this folder".

### Step 4: Make Your First Commit

```bash
git commit -m "Initial commit: Complete Smart AntennaLine Toolkit"
```

This saves your files to the local Git repository with a description message.

### Step 5: Rename the Branch to Main

```bash
git branch -M main
```

This renames your default branch to "main" (GitHub's current standard).

### Step 6: Connect to Your GitHub Repository

Replace `YOUR_USERNAME` with your actual GitHub username:

```bash
git remote add origin https://github.com/YOUR_USERNAME/Smart-AntennaLine-Toolkit.git
```

For example, if your username is "shariquetelco":
```bash
git remote add origin https://github.com/shariquetelco/Smart-AntennaLine-Toolkit.git
```

### Step 7: Push to GitHub

```bash
git push -u origin main
```

**You'll be prompted for your GitHub credentials:**
- Username: your GitHub username
- Password: You need to use a Personal Access Token (not your password)

#### Getting a Personal Access Token:

1. Go to GitHub → Click your profile picture → Settings
2. Scroll down to "Developer settings" (bottom left)
3. Click "Personal access tokens" → "Tokens (classic)"
4. Click "Generate new token" → "Generate new token (classic)"
5. Give it a name like "Smart-AntennaLine-Toolkit"
6. Set expiration (choose how long you want it valid)
7. Check the "repo" checkbox (this gives full repository access)
8. Click "Generate token"
9. **COPY THE TOKEN NOW** (you won't see it again)
10. Use this token as your password when pushing

### Step 8: Verify Upload

1. Go to your GitHub repository page
2. Refresh the page
3. You should see all your files and folders!

## Part 5: Making Future Changes

When you modify files and want to update GitHub:

### Step 1: Check What Changed

```bash
git status
```

This shows which files you've modified.

### Step 2: Add Changes

```bash
git add .
```

Or add specific files:
```bash
git add README.md
git add matlab/antennaLineDesigner.m
```

### Step 3: Commit Changes

```bash
git commit -m "Brief description of what you changed"
```

Example messages:
- `git commit -m "Fixed bug in impedance calculation"`
- `git commit -m "Added new example for patch antenna"`
- `git commit -m "Updated documentation"`

### Step 4: Push to GitHub

```bash
git push
```

## Part 6: Best Practices

### Commit Messages

Write clear, descriptive commit messages:

**Good:**
- "Fixed VSWR calculation error in transmissionLineModel"
- "Added frequency sweep example"
- "Updated README with installation instructions"

**Bad:**
- "update"
- "changes"
- "fix"

### When to Commit

Commit whenever you complete a logical unit of work:
- Fixed a bug
- Added a new feature
- Updated documentation
- Completed an example

### Branching (Advanced)

For major changes, create a new branch:

```bash
git checkout -b new-feature
# Make your changes
git add .
git commit -m "Added new feature"
git push -u origin new-feature
```

Then create a Pull Request on GitHub to merge it.

## Part 7: Common Issues and Solutions

### Issue: "Permission denied"

**Solution:** Make sure you're using your Personal Access Token, not your password.

### Issue: "Repository not found"

**Solution:** Check the URL in your `git remote add origin` command. Make sure the username and repository name are correct.

### Issue: "Everything up-to-date"

**Solution:** You haven't made any new commits. Make changes, then commit them.

### Issue: Forgot to add a file

```bash
git add filename.m
git commit --amend --no-edit
git push -f
```

### Issue: Want to undo last commit

```bash
git reset --soft HEAD~1
```

This undoes the commit but keeps your changes.

## Part 8: Useful Git Commands

### See Commit History

```bash
git log
```

or for a cleaner view:
```bash
git log --oneline
```

### See What You Changed

```bash
git diff
```

### Discard Changes to a File

```bash
git checkout -- filename.m
```

### Pull Latest from GitHub

```bash
git pull
```

### Clone Your Repository on Another Computer

```bash
git clone https://github.com/YOUR_USERNAME/Smart-AntennaLine-Toolkit.git
```

## Part 9: GitHub Repository Settings

### Add a Description

1. Go to your repository page
2. Click the gear icon next to "About"
3. Add description: "MATLAB toolkit for antenna line design and RET simulation"
4. Add topics: `matlab`, `antenna`, `transmission-line`, `ret`, `rf-engineering`

### Enable Issues

1. Go to Settings tab
2. Scroll to Features section
3. Check "Issues"

This allows people to report bugs or suggest features.

## Summary

**Complete Command Sequence (for reference):**

```bash
# Navigate to your folder
cd C:\Shariq\matlab\antenna\Smart-AntennaLine-Toolkit

# Initialize Git
git init

# Add all files
git add .

# First commit
git commit -m "Initial commit: Complete Smart AntennaLine Toolkit"

# Rename branch
git branch -M main

# Connect to GitHub (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/Smart-AntennaLine-Toolkit.git

# Push to GitHub
git push -u origin main
```

**For Future Updates:**

```bash
# Check what changed
git status

# Add changes
git add .

# Commit with message
git commit -m "Your description here"

# Push to GitHub
git push
```

## You're Done!

Your project is now on GitHub as a professional, original repository. Anyone can view it, download it, and learn from it. You can share the link with professors, colleagues, or potential employers.

Your repository URL will be:
`https://github.com/YOUR_USERNAME/Smart-AntennaLine-Toolkit`

For shariquetelco, it would be:
`https://github.com/shariquetelco/Smart-AntennaLine-Toolkit`
