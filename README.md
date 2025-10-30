# r4eady

This folder was created as a clean place to prepare a project for pushing to GitHub.

How to use:

1. Copy your project files into this folder (or run `git clone` here).
2. Remove any local secrets and files that should not be committed (see `.gitignore`).
3. Initialize git and push to your remote repository:

```powershell
cd C:\r4eady
git init
git add .
git commit -m "Initial import"
git branch -M main
# then add your remote and push
# git remote add origin https://github.com/username/repo.git
# git push -u origin main
```

Security reminder: Do NOT commit `.env`, local sqlite files, `public/adminer.php`, or other secrets to a public repo. Rotate any credentials if they were accidentally committed.
