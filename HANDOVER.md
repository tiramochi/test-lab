# Handover

For the next Claude Code session. Read this first, then [PROMPTS.md](PROMPTS.md) for what was asked and done so far.

## What this is

A Windows 11 test VM on Azure, built and deleted with two GitHub Actions buttons. There is no web page any more (removed 2026-12-24, last version `2e49f60`).

| Part | What it does |
|---|---|
| `.github/workflows/testlab-build.yml` | **Build lab** button |
| `.github/workflows/testlab-delete.yml` | **Delete lab** button, and every night after 19:00 JST |
| `bicep/` | `lab.bicep` runs `network.bicep` and `testlab.bicep`. Everything goes into `testlab-<suffix>` (last 4 characters of the subscription ID) |
| `setup.ps1` | Run once per subscription. Makes the managed identity `github-builder` and saves the GitHub secrets |

## Rules that matter

- **Delete only ever removes `testlab-<suffix>`.** The identity lives in the group `github-builder`, which must stay.
- **No stored tokens.** Azure trusts this repo's `main` branch only.
- **Never print an IP address** in a log or summary while the repo can be public.
- **Keep `network.bicep` and `testlab.bicep` names and parameters.** The one-off VM script in the owner's notes uses them.
- **Keep CRLF line endings** on `bicep/testlab.bicep` and `bicep/network.bicep`.
- The PC setup script in the README is also in the `eilesystems/toolbox` repo as `Setup-TestLab.ps1`.
- Docs stay short and plain. Add a `CHANGELOG.md` entry with each push.

## Working with the owner

- Ask before pushing unless the owner says "push". Push straight to `main`.
- Show options before building anything visual.
- Keep answers short, with the exact command to run and what to expect.
- The owner runs the Azure commands. Claude can't reach their Azure.

## Open items

- [ ] Run `setup.ps1` in the new subscription, then **Build lab** and **Delete lab**. Never run for real yet.
- [ ] Clean up what the web page left behind:
  - Azure: the resource group `vmpanel-<suffix>` and the app registration `github-testlab-builder`. `github-deploy` is shared with Tango, so **keep it**.
  - Microsoft Entra: the External ID tenant, if nothing else uses it.
  - GitHub: the token behind the old Build button (your account's **Developer settings**), the secret `TESTLAB_BUILDER_CLIENT_ID` and the environment `testlab`.
