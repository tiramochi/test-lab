# Test Lab

Read [HANDOVER.md](HANDOVER.md) first: what this is, the rules, the gotchas and the open items. [PROMPTS.md](PROMPTS.md) lists what was asked and done so far.

- Ask before pushing unless the owner says "push". Push straight to `main`.
- Each push: add a `CHANGELOG.md` entry at the top.
- Keep CRLF line endings on `bicep/testlab.bicep`, `bicep/network.bicep`.
- Never put secrets in commands, files or logs. The workflows use no stored token: keep it that way. Nothing may print an IP address, because the repo can be public.
- Docs stay short and plain; document every manual fix.
