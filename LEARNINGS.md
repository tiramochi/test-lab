# Learnings

What setting up Test Lab taught, so the next setup (or the next app) skips the mistakes. A few lines each.

## GitHub buttons only (December 2026)
- **A web page for one VM cost more work than the VM.** It needed its own tenant, Key Vault, app plan and a token that expires. Two workflow buttons do the same job.
- **No tokens needed.** Azure trusts the repo's `main` branch directly. A managed identity is enough, with no app registration.
- **Workflow inputs show in the log.** A step prints its `env:` values before any mask applies. Read private inputs from `$GITHUB_EVENT_PATH`, then mask them.
- **Timers stop in quiet public repos** after 60 days, so the build turns the nightly delete back on each time.

The sections below are about the old web page version, removed on 2026-12-24.

## Setup order
- **A new web app starts empty.** With a start command (`gunicorn … app:app`) and no code, it fails with *exit code 3* again and again, then Azure stops it. Deploy the code right after the setup script, then `az webapp start`.
- **Finish the GitHub setup before expecting the page to work.** The code only arrives through the deploy workflow (or `deploy.ps1` by hand).
- **A push doesn't build the VM.** Only the build workflow does (the page's **Build lab** button, or Actions).

## Names and the nightly cleanup
- **Lab Cleanup deletes every resource group with `lab` in its name.** Anything that must stay up needs a name without it (`vmpanel-<suffix>`). Check the cleanup's code, not its README: the README was out of date.
- **Link the External ID tenant to a group that's never deleted.** The link blocks its group from being deleted, so in a nightly-deleted group it breaks the cleanup.

## Sign-in (External ID)
- **Attach the app to the user flow.** Otherwise the sign-in page says the account doesn't exist, with a broken "create account" link.
- **Tick ID tokens on the app registration.** Without a client secret, sign-in depends on it. Missing it = email code works, then 401 or a white page at `/.auth/login/aad/callback`. Check this first.
- **That 401 is settings, not code.** Redeploying doesn't help. Next suspects: client ID or issuer (`az webapp auth microsoft show … -o json`), then admin consent. The browser's Network tab shows Microsoft's `AADSTS…` error on the `callback` request.

## Azure
- **F1 (Free) runs out:** 60 CPU minutes a day, and sign-in plus Key Vault add background CPU. The symptom is *403 Site Disabled*. Use B1 if it keeps happening.
- **`az webapp log tail` shows only Azure's messages** until container logging is on (`az webapp log config … --docker-container-logging filesystem`).
- **Keep secrets in Key Vault, not in commands.** Paste tokens when the script asks, so they stay out of shell history.
- **Trim pasted IDs.** A client ID with a hidden line break made every sign-in end in 401 at the callback.

## GitHub
- **Environments need a public repo on GitHub Free.** Claude can only create private repos, so make it public before `setup-github.ps1`.
- **Add the GitHub environment and secrets by hand.** `setup-github.ps1` does the Azure side and prints the four values; a fine-grained token can't save them. Never widen the Build lab token for this: the web page uses it.
- **Missing secrets look like a login error** (*Ensure 'client-id' and 'tenant-id' are supplied*): GitHub passes empty values for secrets that don't exist.
- **Add the environment's `main` rule yourself.** GitHub auto-creates an environment a workflow names, but with no branch rule.
- **The GitHub "secrets" are IDs, not passwords.** The script looks them up in Azure; GitHub signs in with short-lived tokens.
