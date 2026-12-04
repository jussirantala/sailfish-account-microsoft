---
layout: default
title: Sign-in time limits
---

[← Overview](./)

# Sign-in time limits

Jolla's embedded sign-in view gives up silently:

| Limit | Where |
|---|---|
| **5 minutes** | a `QTimer` in `libjollasignonuiservice-qt5` (`SignonUiService::openListeningPort`) |
| **10 minutes** | the D-Bus call timeout in `libjollasignontrampolineservice-qt5` (`TrampolineService::queryDialog` / `refreshDialog`) |

If you're still on Microsoft's pages when a limit hits, finishing them does
nothing. The account page then shows **"Access grant not present"** and no
account is created. Neither limit can be configured.

Most sign-ins with a password and a code fit within 5 minutes.
*Federated* sign-ins often don't, for example
"Sign in with GitHub" followed by GitHub's two-factor prompt.

## When to apply it

On the original Jolla devices, Microsoft's sign-in goes through their
general login page (often "Sign in with GitHub", plus two-factor), which
can take several minutes on a first sign-in. The limits are shorter than
that, so on those devices it's worth raising them **before the first
sign-in attempt** rather than after a failure. Other devices, or a Microsoft
login that answers in seconds, don't need it.

## Optional patch

The package installs `patch-jolla-signon-timeouts` but never runs it. The
tool rewrites the two millisecond constants in the installed libraries:

```
devel-su patch-jolla-signon-timeouts status
devel-su patch-jolla-signon-timeouts apply --minutes 60
systemctl --user restart jolla-signon-ui      # as the normal user
```

Then close Settings completely and add the account again.

To undo:

```
devel-su patch-jolla-signon-timeouts restore
systemctl --user restart jolla-signon-ui
```

How it stays safe:

- It only patches the exact **aarch64 0.4.23** builds shipped with
  Sailfish OS 5.2.0.22, identified by SHA-256. Any other build is left
  alone.
- `restore` rebuilds the original from the patched file. The result must
  match the known SHA-256 again.
- Files are replaced atomically. Running processes keep the old copy until
  they restart.
- A system update replaces the libraries and drops the patch. Re-run it if
  you need it again. You only need it while adding or re-signing an account,
  not for syncing.

This is a workaround. The proper fix belongs in Jolla's sign-in service.
