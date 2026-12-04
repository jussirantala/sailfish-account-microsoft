# sailfish-account-microsoft

Email for **personal** Microsoft accounts (`@outlook.com`, `@hotmail.com`,
`@live.com`, `@msn.com` and their country variants) in the stock Sailfish OS
Mail app. Adds a **Microsoft** entry to *Settings → Accounts → Add account*,
signs in with OAuth2, and syncs mail over IMAP/SMTP with XOAUTH2.

**Documentation: https://jussirantala.github.io/sailfish-account-microsoft/**

- [Register the Entra application](https://jussirantala.github.io/sailfish-account-microsoft/setup.html) (needs an Entra directory)
- [Install and add the account](https://jussirantala.github.io/sailfish-account-microsoft/install.html)
- [Install with an AI agent](https://jussirantala.github.io/sailfish-account-microsoft/agent.html): a copy-paste prompt that does the whole setup on the phone
- [Sign-in time limits](https://jussirantala.github.io/sailfish-account-microsoft/time-limits.html)
- [How it works](https://jussirantala.github.io/sailfish-account-microsoft/how-it-works.html)
- [Troubleshooting](https://jussirantala.github.io/sailfish-account-microsoft/troubleshooting.html)

Email only: no calendar or contacts. Not for work/school (Microsoft 365)
accounts; use the built-in Exchange account for those.

## Quick start

Before you start: turn on developer mode on the phone and
[register an Entra application](https://jussirantala.github.io/sailfish-account-microsoft/setup.html)
to get your client id.

```
devel-su pkcon install-local sailfish-account-microsoft-*.noarch.rpm   # from Releases
devel-su microsoft-mail-set-client-id YOUR_CLIENT_ID
```

On an original Jolla device, expect Microsoft's sign-in to go through
"Sign in with GitHub" and take several minutes; consider Jolla's
[sign-in time limits](https://jussirantala.github.io/sailfish-account-microsoft/time-limits.html)
*before* the first attempt.

Then *Settings → Accounts → Add account → Microsoft*.

## Tested on

| | |
|---|---|
| Device | Jolla Phone (aarch64) |
| OS | Sailfish OS 5.2.0.22 (Finlayson) |
| Sign-in libraries | `libjollasignonuiservice-qt5` / `libjollasignontrampolineservice-qt5` 0.4.23 |
| Account | personal `@live.it` address, signed in through GitHub with two-factor |

| Feature | Status |
|---|---|
| Adding the account (sign-in, consent, token exchange) | ✅ works. This account needed the [time limit patch](https://jussirantala.github.io/sailfish-account-microsoft/time-limits.html) because its sign-in takes about 10 minutes |
| Receiving mail (IMAP sync of folders and messages) | ✅ works |
| Sending mail (SMTP) | ✅ works |
| Account settings page | ✅ works |
| *Update log-in details*, error page after a failed sign-in | not tested yet |
| Other Sailfish OS versions, devices, `@outlook.com` / `@hotmail.com` addresses | not tested; should work the same (same endpoints) |

Reports from other devices and addresses are welcome in the
[issues](https://github.com/jussirantala/sailfish-account-microsoft/issues).

## Repository

| Path | Contents |
|---|---|
| `settings/accounts/` | Account provider, email service and the Settings pages (QML) |
| `tools/` | `microsoft-mail-set-client-id`, `patch-jolla-signon-timeouts` |
| `rpm/` | Package spec (noarch) |
| `tests/` | Unit tests for the tools (`python3 -I tests/test_tools.py`) |
| `docs/` | GitHub Pages site |

## License

BSD-3-Clause, see [LICENSE](LICENSE).
