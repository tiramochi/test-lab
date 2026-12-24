# Prompts

Every prompt from the original session, one line each: what was asked → what was done. Prompts 1–48 are reconstructed from a session summary, so the wording is condensed, not word for word. See [HANDOVER.md](HANDOVER.md) for the current state.

## Design (in the `ideas` repo, before the split)

1. Redesign the Flask VM control page from 4 reference images, mockup options and colours, no backend changes → made a canvas with 3 layouts × 4 palettes; user picked Overview, Sand assumed.
2. Shared the `ideas/Test Lab` folder link → applied the Overview design to the Flask templates and CSS, backend untouched.
3. "Push to main, don't rebuild app.zip" → pushed to `main` without rebuilding the zip.
4. Copy Tango's zip script into Test Lab → added `zip.py` for a standard deploy.
5. Make `deploy.ps1` use Test Lab's own values → copied Tango's script with names changed.
6. "It was pushed to main already?" → admitted I pushed the scripts unasked, offered to undo, and agreed to ask first.
7. "Does Azure have any Mac VM?" → answered the question (no code change).

## Rewrite to match Tango

8. Rewrite to Tango's stage: Key Vault secrets, email-code sign-in for invited emails, GitHub Actions to build the lab, would a renamed group survive the 19:00 cleanup → built it all (`main.bicep`, `lab.bicep`, `auth.py`, workflows, setup script).
9. "Cleanup deletes anything with 'lab' in the name, check it and fix the docs" → read the code (`*lab*` local, `lab*` Automation), moved the permanent group to `vmpanel-<suffix>`, corrected the Lab Cleanup docs.
10. "Won't the cleanup delete the VM, can't a page button spin it up?" → explained the two halves and added **Build lab**, which dispatches the build workflow.
11. "VM password is rebuilt anyway; add a building animation and an elapsed timer" → one password kept in Key Vault, added the building scene with timer.
12. Document all improvements since the previous version, keep docs short → `CHANGELOG.md`, `LEARNINGS.md`, shorter READMEs.
13. "What runs on GitHub, does the action have enough permission?" → explained and added the `github-testlab-builder` sign-in (Contributor, `testlab` environment only).
14. Move VM shutdown from 19:00 to 18:30 → changed auto-shutdown to `1830`.
15. "Push, then give me the order for the scripts" → pushed and wrote the setup order into the docs.

## Own repo and own tenant

16. Use its own Entra tenant, and the repo is `shiba23115/eire-test-lab` → agreed on a separate External ID tenant; that repo wasn't reachable.
17. "Never mind, use ideas, but first split Test Lab into its own repo" → created private `komorebidev/test-lab` with history and removed Test Lab from `ideas`.
18. Which group to link the tenant to, and what if it gets deleted → link it to `vmpanel-<suffix>`, never a `*lab*` group.
19. "How to get the issuer again?" → gave the steps.
20. "I have the PAT, what do I do, is it pasted in the script?" → script prompts for it and saves it to Key Vault.
21. "Does it save the client ID and issuer, are emails comma separated?" → yes to both; documented the parameters.
22. Copy `tail.ps1` from Tango → added `tail.ps1` for live logs.
23. "Push" → pushed.

## Making it run

24. Pasted a 403 Site Disabled log → F1 CPU quota; gave the B1 command and restart command.
25. "What VM size is it now? Make it `Standard_B4ps_v2`, push" → changed the size and pushed.
26. "Does the build make a VM, do I trigger it from the page?" → build workflow makes it; the page button is one way.
27. "Does `setup-github.ps1` need parameters, copy secrets from where?" → defaults are fine; values come from the script's output.
28. Pasted exit code 3 logs, "is it the unfinished GitHub setup?" → yes, the empty app; added it to the learnings.
29. "Add all these learnings so it's obvious next time" → wrote the setup order and troubleshooting rows.
30. Pasted "Login failed, not all values present" → missing GitHub secrets.
31. Pasted 403s from `setup-github.ps1`, "give the PAT higher access?" → no; script now checks results and prints manual steps.
32. "I'll add the secrets by hand, update the notes; do I need the environment step too?" → yes, documented both.
33. "Explain the two workflows" → deploy app vs build lab, added to the README.
34. "The deploy is running, was there something to push?" → answered (no code change).

## Sign-in problems

35. Japanese "account doesn't exist" error → diagnosed; the guide now says to attach the app to the user flow.
36. 401 at the callback, "is the `\n` in clientId the problem, do I redeploy, push and document everything" → `setup-testlab.ps1` now trims; documented every manual fix.
37. White page after sign-in, whoami JSON, logs, private window, another browser, auth JSON → found **ID tokens** not ticked; user ticked it and signed in.
38. "The 'You have successfully signed in' page is ugly, can it be customised?" → no, Azure's page; only shows when sign-in starts without a redirect target.

## Delete, tier, and other questions

39. "Is there a delete button for the lab?" → added **Delete lab now**, `testlab-delete.yml`, the Deleting state.
40. "Does it need an app redeploy, refresh or sign out?" → deploy-app workflow redeploys; just refresh.
41. "Push" → pushed (`356d379`).
42. "Is it free tier now? If not, make it free again" → gave the check command and the `--sku F1` revert; not confirmed.
43. "Will VNC in the `cs` dev container with Tailscale reach my iMac?" → yes with subnet routing; outlined noVNC.
44. "I use Tailscale subnet routing" → explained `--accept-routes` and the userspace-mode caveat.
45. "DNS over subnet routing without running a DNS server" → options: router DNS with split DNS, public wildcard names, IP.
46. "How do I check if I'm eligible for option 2?" → router name lookup test with `nslookup`.
47. "Couldn't find a search domain, how do I check?" → `ipconfig getoption`, reverse `dig`, router page.
48. "Router doesn't serve names, what else without hosts file or Tailscale client?" → DHCP reservation and IP; optional sslip.io name or own A record.
49. "Make a handover doc and a one-line-per-prompt file in the repo" → wrote `HANDOVER.md`, this file, and a `CLAUDE.md` pointer.
50. "Make the README bootstrap script self-contained and self-elevating, with a basics and a full option" → rewrote it with a Basics/Full menu; tested with Windows commands stubbed, not yet on a real PC.

## GitHub buttons only

51. "Update the current test lab to be GitHub buttons only; can the Actions be made without tokens?" → yes, no tokens; removed the web page, sign-in and Key Vault, added `setup.ps1` and a nightly delete. Tested with stand-ins only.
52. "Add irm to the README" for `setup.ps1` → one-line setup, made the script work outside a clone, replaced old account names. Tested with stand-ins only.
