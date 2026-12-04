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

```
devel-su pkcon install-local sailfish-account-microsoft-*.noarch.rpm   # from Releases
devel-su microsoft-mail-set-client-id YOUR_CLIENT_ID
```

Then *Settings → Accounts → Add account → Microsoft*.

## Repository

| Path | Contents |
|---|---|
| `settings/accounts/` | Account provider, email service and the Settings pages (QML) |
| `tools/` | `microsoft-mail-set-client-id`, `patch-jolla-signon-timeouts` |
| `rpm/` | Package spec (noarch) |
| `tests/` | Unit tests for the tools (`python3 -I tests/test_tools.py`) |
| `docs/` | GitHub Pages site |

Tested on a Jolla Phone with Sailfish OS 5.2.0.22.

## License

BSD-3-Clause, see [LICENSE](LICENSE).
