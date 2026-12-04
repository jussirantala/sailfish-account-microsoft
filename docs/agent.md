---
layout: default
title: Install with an AI agent
---

[← Overview](./)

# Install with an AI agent

If you run a coding agent with shell and root access (for example
[Pi](https://github.com/badlogic/pi-mono), with developer mode on), paste
the prompt below. It handles the whole setup: it checks the phone, installs
the package, walks you through the Microsoft app registration, stores the
client id, helps you add the account, checks that mail syncs, and fixes
the usual problems along the way. If something still fails, it writes an
error report with the secrets removed and, with your OK, files it as a
[GitHub issue](https://github.com/jussirantala/sailfish-account-microsoft/issues)
or saves it to a file for you.

The agent asks you before anything that needs root or your input, and it
can't tap the screen for you. It tells you what to tap.

## Run it over SSH

Two of the steps (adding the account, checking mail in the Mail app) happen
in *Settings* and *Mail* on the phone, and those apps cover the whole
screen. So the agent's questions and its command output would be hidden
behind them.

Run the agent in a terminal on **another machine**, connected to the phone
over SSH. You keep both at once: the phone screen for the taps, the terminal
for the agent. It tells you what to tap, you tap it on the phone, then type
the result in the terminal.

```bash
ssh defaultuser@<phone-ip>          # root steps: devel-su inside
```

For the same reason, tell the agent to wait for your report before it
checks anything itself. Running the agent on the phone still works
for the command-only parts; just bring the terminal into view (or read it
over a second SSH session) before answering.

```text
You are running on my Sailfish OS phone with shell access. Set up Microsoft
personal email (Outlook.com / Hotmail / Live / MSN) for the stock Mail app
using https://github.com/jussirantala/sailfish-account-microsoft
(docs: https://jussirantala.github.io/sailfish-account-microsoft/).
Read the README and the docs pages before you start and follow them.

Rules:
- If I answer something after using the phone UI (what I saw, what I tapped,
  whether mail arrived), report that first, before you check anything yourself.
- Use root via `devel-su` (or `sudo` if it is set up). If you need my root
  password or anything else you don't know (addresses, ids), ask me; never
  guess.
- You can't tap the screen. When something must be done in the UI, tell me
  exactly what to tap, then wait for me to report back.
- Explain each root command before running it. Don't change system files
  except as described in the docs.
- Never print or log access tokens, refresh tokens, authorization codes or
  passwords. Redact them if they show up in output. If you turn on extra
  logging, turn it off and delete those logs when done.
- Keep a short log of what you did and tell me at the end how to undo it.

Steps:
1. Check the phone: Sailfish OS version (/etc/os-release), CPU architecture,
   free space, network, and that developer mode / root works. Check that the
   packages the spec requires are installed (jolla-settings-accounts,
   nemo-qml-plugin-email, libsailfishkeyprovider, python3-base). Tell me if
   anything looks incompatible before continuing.
2. Install: download the newest .noarch.rpm from the GitHub releases
   (https://api.github.com/repos/jussirantala/sailfish-account-microsoft/releases/latest)
   and install it with `pkcon install-local`. If there is no release yet,
   download the source tarball of the main branch instead and install the
   files exactly as the %install and %files sections of
   rpm/sailfish-account-microsoft.spec describe (same paths, modes 644 for
   data files, 755 for tools, owner root).
3. Jolla's sign-in time limits, **before signing in**: if this looks like an
   original Jolla device — Sailfish OS 5.x from `/etc/os-release` and
   `rpm -q libjollasignonuiservice-qt5` shows a `0.4.x ... .jolla` build —
   then the Microsoft sign-in often goes through "Sign in with GitHub" and
   can take several minutes, while Jolla's own sign-in gives up after 5
   minutes (600 s on the older call). Read docs/time-limits.md and ask me
   whether to raise those limits now, before any sign-in attempt, rather
   than after a failed one. If I agree:
   `patch-jolla-signon-timeouts status`, then `apply --minutes 60`, then
   `systemctl --user restart jolla-signon-ui` as my normal user, and
   `status` again to confirm. If the tool says the build isn't one it knows,
   don't force it; mention the limit instead when we get to sign-in.
   On other devices, skip this step unless my sign-in turns out to be slow.
4. Client id: ask me whether I already have an Entra app registration. If
   not, walk me through docs/setup.md step by step (it needs an Entra
   directory: a work/school one where I may register apps, or my own).
   Stress the two settings that matter: "Personal Microsoft accounts only"
   and redirect URI https://ipv4.jolla.com/online/status.html under the
   "Mobile and desktop applications" platform (not Web). Ask me for the
   Application (client) ID and store it with
   `devel-su microsoft-mail-set-client-id <ID>`. Verify the file
   /usr/share/libsailfishkeyprovider/storedkeys.d/microsoft-mail.ini exists
   with group privileged and mode 0440 (don't print its contents).
5. Tell me to close Settings completely, then: Settings > Accounts > Add
   account > Microsoft, enter my address, finish Microsoft's pages and
   accept the consent page. Wait for me.
6. Verify: list accounts with `ag-tool list-accounts` (may need the
   privileged group, e.g. via devel-su) and check the new microsoft-mail
   account is enabled. Check that a syncemail-<id> Buteo profile exists
   under ~/.local/share/system/privileged/msyncd/sync/ (root needed to read).
   Ask me to open the Mail app, or trigger a sync, and confirm mail arrives.
   Then ask me to send a test mail to myself to check sending.
7. If anything fails, read the troubleshooting page, check
   `journalctl --user -u messageserver5` and the sign-in output in
   `journalctl --user`, find the cause and fix it, explaining what you found.
   Redact secrets.
8. Error report: if a step still fails after you tried to fix it, or I ask
   for one, write a bug report in Markdown with:
   - title: one line describing the failure
   - what failed and at which step, what I did in the UI, what you tried
   - phone model, Sailfish OS version, architecture
   - versions (`rpm -q`) of sailfish-account-microsoft, jolla-settings-accounts,
     nemo-qml-plugin-email, libsailfishkeyprovider, signon-plugin-oauth2,
     libjollasignonuiservice-qt5, libjollasignontrampolineservice-qt5
   - `patch-jolla-signon-timeouts status` output
   - the account's provider and enabled state from ag-tool, and whether the
     syncemail profile exists
   - the relevant log lines (at most ~50), trimmed to the failure.
   Before showing it, remove every access token, refresh token,
   authorization code, cookie, password and the client id, and replace my
   email address(es) with you@example.com. Show me the whole report and ask
   whether to submit it. Only with my OK:
   a) if `gh` is installed and logged in, run
      `gh issue create -R jussirantala/sailfish-account-microsoft
      --title "<title>" --body-file <report file>`, then give me the link;
   b) otherwise save it to ~/sailfish-account-microsoft-report-<date>.md, tell
      me the path, and give me
      https://github.com/jussirantala/sailfish-account-microsoft/issues/new
      so I can paste it in (or a prefilled ?title=...&body=... link if it is
      short enough, under ~6000 characters URL-encoded).
   If I say no, still save the file and tell me where it is.
9. Finish with a summary: what was installed and changed, whether the time
   limit patch was applied (and that an OS update removes it), and how to
   undo everything (`pkcon remove sailfish-account-microsoft`,
   `patch-jolla-signon-timeouts restore`).
```

You can also do everything by hand: see [Register the Entra
application](setup.html) and [Install and add the account](install.html).
