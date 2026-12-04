# Forex Academy (offline iPhone app)

Needs iOS 16 or newer. Prices are random practice prices.

## 1. Upload to GitHub (on your computer)
1. Extract this ZIP.
2. Create a new repository on github.com (Public gives free builds).
3. Add file > Upload files: drag in the `Sources` folder, `project.yml` and `README.md`. Commit.
4. Add file > Create new file. Name it exactly `.github/workflows/build.yml`,
   paste everything from `build.yml.txt`, and commit.

## 2. Build
Open the Actions tab > Build iPhone app. Wait for a green tick
(or press Run workflow). Open the run and download ForexAcademy-ipa.
Extract it to get ForexAcademy.ipa.

If it shows a red cross, open the failed step and screenshot the error.

## 3. Install
1. Install Sideloadly on the computer (on Windows it also needs Apple's iTunes and iCloud;
   follow the Sideloadly site's instructions).
2. Connect the iPhone by cable and tap Trust.
3. Drag ForexAcademy.ipa into Sideloadly, enter your Apple ID, press Start.
4. iPhone: Settings > General > VPN & Device Management > trust your Apple ID.
5. iPhone: Settings > Privacy & Security > Developer Mode > On, then restart.

With a free Apple ID the app expires after 7 days. Install the same IPA again to refresh it.
Do not delete the app first, or your accounts and trades will be lost.
