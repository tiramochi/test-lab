# Test Lab changes

Newest first. Each entry: what changed and why, in a few lines.

## 2026-12-24 · Setup in one line
- `setup.ps1` now runs with `irm … | iex` in Cloud Shell, so there is no repo to clone first. Outside a clone it sets up `tiramochi/test-lab`; in a clone or fork it still sets up that repo.
- **Fix:** the README and handover used the old account names `komorebidev` and `shiba23115`. Someone else could register those names, so commands must not point at them.
- Tested with stand-ins for Azure and GitHub, not yet on a real subscription.

## 2026-12-24 · GitHub buttons only
- The web page, its email sign-in, Key Vault and GitHub token are gone. **Build lab** and **Delete lab** in GitHub Actions do the work, and the Azure portal shows the IP address and starts or stops the VM.
- One `setup.ps1` replaces three setup scripts. It moves the lab to any tenant or subscription.
- GitHub now deletes the lab every night after 19:00 itself, so it no longer depends on Lab Cleanup.
- **Fix:** the typed IP address no longer shows in the run log. In a public repo, anyone could read it.
- The old version is still in the history: `2e49f60`.

## 2026-12-23 · Setup script: Basics or Full
- The README's first-time setup script now asks for **Basics** (winget, App Installer, Windows App, Prevent Computer Sleep) or **Full** (Basics plus Azure VPN Client, WinSCP and the DigiCert certificates).
- It restarts itself as administrator, so it can be pasted into any PowerShell window.
- One failed app no longer stops the rest; failures are listed at the end.
- Docs only; nothing deploys.

## 2026-12-12 · Handover
- New `HANDOVER.md` (state, rules, gotchas, open items) and `PROMPTS.md` (every prompt, one line: asked → done), plus a short `CLAUDE.md` pointing Claude Code at them.
- Docs only; nothing deploys.

## 2026-12-10 · Delete lab now
- **Delete lab now** under Power (with a confirmation) removes the lab right away instead of waiting for 19:00.
- New workflow `testlab-delete.yml`; it only deletes `testlab-<suffix>` and never runs at the same time as a build.
- The page shows **Deleting…** with the timer (the blocks fly off), then **Not built**. The web page itself still can't delete anything.

## 2026-12-10 · Sign-in fix: ID tokens
- The 401 / white page after the email code was **ID tokens** not ticked on the app registration. Setup guide and learnings now say so up front.

## 2026-12-10 · Everything from the first setup, written down
- Setup guide: handy commands, how to find the issuer, how to enter emails and the token, why the environment rule matters, first sign-in creates your account.
- New problems: Actions login error (missing secrets), broken sign-up link (user flow), 401 from a client ID with a line break (script now trims).
- README explains the two workflows.

## 2026-12-10 · Setup learnings
- New `LEARNINGS.md`; setup guide now starts with the order of steps and warns that the app fails until its code is deployed.
- Troubleshooting table: exit code 3, Site Disabled, missing app logs, private repo.

## 2026-12-10 · Bigger VM
- Lab VM is now `Standard_B4ps_v2` (4 vCPUs, 16 GiB), up from `B2ps_v2` (2 vCPUs, 8 GiB).
- Applies to labs built from now on.

## 2026-12-10 · Live logs
- `tail.ps1` copied from Tango: streams the web app's logs.

## 2026-12-09 · Own repo and own sign-in tenant
- Moved out of `komorebidev/ideas` into this repo, with its history.
- Sign-in gets its own External ID tenant instead of sharing Tango's.

## 2026-12-09 · VM shuts down at 18:30
- Auto-shutdown moved from 19:00 to 18:30 so it no longer clashes with the 19:00 cleanup.
- Applies to labs built from now on.

## 2026-12-09 · Building animation and timer
- **Building** card now has a little hard-hat monitor stacking blocks, and an elapsed timer.
- The page checks every 15 s and reloads only when the build is done, so the animation never freezes.
- After 15 minutes it suggests checking the run on GitHub.

## 2026-12-09 · Web app moved to `vmpanel-<suffix>`
- Lab Cleanup deletes every resource group with **"lab"** in its name, so `testlabapp-<suffix>` was wiped nightly.
- The permanent half now lives in `vmpanel-<suffix>` (no "lab", no "test").
- Lab Cleanup docs now show the real patterns.

## 2026-12-09 · Build lab button, Key Vault, email sign-in
- **Build lab** on the page brings the VM back after the 19:00 delete (5–10 min), with Remote Desktop allowed from your IP.
- **Allow my IP** when you move between home and office.
- **No secrets to type:** one random VM password in Key Vault, reused by every rebuild. Replaces the old `${today}Pass!` pattern.
- **Email-code sign-in**, invite only (first through Tango's External ID tenant).
- **GitHub Actions** deploys the app on push and builds the lab on request.
- Bicep split into a permanent half (`main.bicep`) and the nightly lab (`lab.bicep`).

## 2026-11-27 · Deploy scripts
- `zip.py` and `deploy.ps1` copied from Tango, so both apps deploy the same way.

## 2026-11-27 · New design
- Replaced the plain Bootstrap page: big IP with copy, hidden password with reveal, coloured status, phone layout.

## Before
- One Bootstrap page with the VM status, IP, credentials and Start/Stop. Password typed in on every deploy.
