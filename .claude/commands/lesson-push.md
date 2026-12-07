---
description: Security-scan this project, push it to GitHub, deploy it to GitHub Pages with CI/CD, and fill in the README and About section
argument-hint: <owner/repo or GitHub URL>
---

Publish this project to GitHub. Target repository: `$ARGUMENTS`

Do the steps in order. Nothing leaves this computer until the security scan has passed and the user has confirmed. If a step fails, stop and report what happened and what is already online.

## 0. Setup

- **Repository:** if the target above is empty, ask for it (`owner/repo` or URL). If it doesn't exist yet, ask whether to create it, and whether public or private. GitHub Pages on a free account needs a public repository.
- **Tools:** check for `git` and `gh`. If either is missing, ask the user to install it, then restart Claude Code:
  - `winget install --id Git.Git -e`
  - `winget install --id GitHub.cli -e`
- **Sign-in:** run `gh auth status`. If signed out, ask the user to run `gh auth login` themselves. Never ask for a password or token.
- **Existing state:** check whether this is already a git repository, which remote it has, and whether the target repository already has commits. If the remote differs from the target, or histories have diverged, ask before changing anything. Never force-push.

## 1. Security scan (before any commit or push)

1. Make sure `.gitignore` exists and covers at least:
   ```
   .claude/settings.local.json
   CLAUDE.local.md
   .env
   .env.*
   *.pem
   *.key
   *.pfx
   *.log
   ```
2. If there is no repository yet, run `git init -b main`. List exactly what would be uploaded with `git ls-files --cached --others --exclude-standard`.
3. Check **every** file on that list, and any existing commits (`git log -p --all`), for:
   - API keys, access tokens, passwords, private keys and connection strings
   - personal data: real names, email addresses, phone numbers, home addresses, ID numbers, client records
   - local paths that reveal a username (such as `C:\Users\...`)
   - files that don't belong online: spreadsheets, documents, exports, backups, archives
4. Check the commit identity (`git config user.name` and `git config user.email`). Commit emails are public, so suggest the GitHub `noreply` address and let the user choose.
5. Look for unfinished public content (`REPLACE`, `Placeholder`, `[Your Firm Name]`, `example.com`, `YOUR_FORM_ID`). These are not secrets, but visitors will see them. Unverified figures and sample testimonials must not appear as real.

Report each finding with file and line, without printing secret values in full. If a secret or personal data is found, stop until it is fixed. A secret that was ever committed must also be revoked by the user, since deleting the file leaves it in history.

## 2. README

Create `README.md`, or update it without discarding what the user wrote. Include what the project is, the live site link, how to preview it locally, what to customise, and how deployment works. Describe only what is really in the project.

## 3. CI/CD

Create or update `.github/workflows/deploy.yml`. Keep any existing workflows.

```yaml
name: Check and deploy
on:
  push:
    branches: [main]
  pull_request:
  workflow_dispatch:

permissions:
  contents: read

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Check the page
        run: |
          test -s index.html
          grep -qi "<title>" index.html
          grep -qi 'name="viewport"' index.html
      - name: Check for committed secret files
        run: |
          ! git ls-files | grep -Ei '(^|/)(\.env(\..*)?|settings\.local\.json)$|\.(pem|key|pfx)$'

  deploy:
    needs: check
    if: github.ref == 'refs/heads/main' && github.event_name != 'pull_request'
    runs-on: ubuntu-latest
    permissions:
      contents: read
      pages: write
      id-token: write
    concurrency:
      group: pages
      cancel-in-progress: false
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - uses: actions/checkout@v4
      - name: Collect website files only
        run: |
          mkdir _site
          cp index.html _site/
      - uses: actions/configure-pages@v5
      - uses: actions/upload-pages-artifact@v3
        with:
          path: _site
      - id: deployment
        uses: actions/deploy-pages@v4
```

If `index.html` uses other local files (images, CSS, scripts), add them to the "Collect website files only" step. Never publish the whole folder.

## 4. Confirm, then push

Repeat the scan on any file created or changed since step 1. Then show the user:

- the target repository and whether it is public
- the list of files to be uploaded
- scan results, including remaining placeholders
- the Pages address that will become public

Wait for a clear yes. Then commit, set the `origin` remote, and enable Pages with GitHub Actions as the source before pushing:

```
gh api -X POST repos/OWNER/REPO/pages -f build_type=workflow
```

If Pages is already enabled, use `-X PUT` instead. Then push `main`.

## 5. About section

Set a one-line description, the Pages link as the website, and a few relevant topics. Get the real link from the API rather than guessing it:

```
gh api repos/OWNER/REPO/pages --jq .html_url
```

```
gh repo edit OWNER/REPO --description "..." --homepage "PAGES_URL" --add-topic "..."
```

If a description, website or topics already exist, show old and new before replacing them.

## 6. Verify and report

- Watch the workflow run with `gh run watch`. If it fails, read the logs, fix the cause, and scan again before pushing the fix.
- Confirm the Pages URL loads and shows this site. A first deployment can take a few minutes.
- Report the repository link, the live link, the workflow result, the About settings, and anything still unfinished.
