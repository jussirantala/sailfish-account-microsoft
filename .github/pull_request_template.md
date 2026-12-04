<!-- Before you paste anything: remove sign-in tokens, authorization codes,
cookies, passwords and your client id, and replace any email address with
you@example.com. -->

### What

<!-- One or two lines: what this changes and why. -->

### How to test

1.
2.

### Tested on

| | |
| --- | --- |
| Device | Jolla Phone / C708 / other |
| Sailfish OS | 5.2.0.22 / other |
| Install method | from the release RPM / from source |

The QML pages in `settings/accounts/ui/` can only be checked by opening
them in Settings on a phone — there is no headless QML checker. State
which pages you opened.

### Checklist

- [ ] `python3 -I tests/test_tools.py` passes
- [ ] `rpm/sailfish-account-microsoft.spec` `%files` updated for any new
      installed file, and the RPM build job passes
- [ ] Docs under `docs/` updated when behaviour changes (the Pages site
      builds from them)
- [ ] Commit messages follow Conventional Commits
- [ ] History squashed before merge, and no personal email addresses, tokens
      or client ids left in it
