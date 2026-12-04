---
layout: default
title: Install and add the account
---

[← Overview](./)

# Install and add the account

Prefer to have it done for you? Use the [AI agent prompt](agent.html).

## 1. Install the package

Download `sailfish-account-microsoft-*.noarch.rpm` from the
[latest release](https://github.com/jussirantala/sailfish-account-microsoft/releases/latest)
to the phone. Then, in a terminal (developer mode):

```
devel-su pkcon install-local sailfish-account-microsoft-*.noarch.rpm
```

## 2. Store your client id

Use the id from [the Entra registration](setup.html):

```
devel-su microsoft-mail-set-client-id YOUR_CLIENT_ID
```

This writes an encoded key file to
`/usr/share/libsailfishkeyprovider/storedkeys.d/microsoft-mail.ini`
(group `privileged`, mode 0440). The sign-in page and the Mail sync both
read the id from there. System updates don't touch it.

Tip: if `/etc/sailfish-account-microsoft/client_id` exists before you
install the package, the package stores the id automatically.

## 3. Add the account

1. **Settings → Accounts → Add account → Microsoft**.
2. Enter your address (for example `you@hotmail.com`) and tap **Sign in**.
3. Complete Microsoft's sign-in pages and accept the consent page.
4. The account appears in the list. Open the **Mail** app. The first sync
   can take a minute.

Finish the sign-in within **5 minutes**. See
[sign-in time limits](time-limits.html) if your sign-in takes longer, for
example with GitHub or Google sign-in plus two-factor.

## Account settings

Tap the account in *Settings → Accounts* to set your name, signature, sync
schedule and folder sync. Pull down for:

- **Sync**: sync now
- **Update log-in details**: sign in again if Microsoft revoked access,
  for example after a password change
- **Delete account**

## Uninstall

Delete the account in Settings first, then:

```
devel-su pkcon remove sailfish-account-microsoft
```

Removing the package also deletes the stored client id.
