---
layout: default
title: How it works
---

[← Overview](./)

# How it works

```
Settings → Add account → Microsoft
   │  microsoft-mail.qml (address, login_hint)
   ▼
Sailfish Accounts & SSO (signond + signon-plugin-oauth2)
   │  OAuth2 authorization code + PKCE against
   │  login.microsoftonline.com/consumers
   ▼
libaccounts account  ── service microsoft-mail-email
   │  imap4/* and smtp/* configuration, auth/plugin = sso
   ▼
QMF (messageserver5) ── IMAP imap-mail.outlook.com:993 (SSL)
                     └─ SMTP smtp-mail.outlook.com:587 (STARTTLS)
                        both XOAUTH2, tokens from signond
Buteo (msyncd) ── syncemail profile: scheduled / always-on sync
```

## Pieces

| File | Purpose |
|---|---|
| `microsoft-mail.provider` | Adds the *Microsoft* entry to *Add account* (user group `account-email`). |
| `microsoft-mail-email.service` | Email service: OAuth2 method and the `syncemail` Buteo sync profile template. |
| `microsoft-mail.qml` | Sign-in flow. Asks for the address, runs OAuth2 with `login_hint`, then writes the IMAP/SMTP configuration and enables the account. |
| `microsoft-mail-settings.qml`, `MicrosoftMailSettingsDisplay.qml` | Page shown when you tap the account: name, signature, sync schedule, folders. |
| `microsoft-mail-update.qml` | *Update log-in details*: signs in again and replaces the stored tokens. |
| `microsoft-mail-set-client-id` | Stores the Entra client id as a `libsailfishkeyprovider` key. |
| `patch-jolla-signon-timeouts` | Optional [time limit patch](time-limits.html). |

## Scopes

`offline_access`, `https://outlook.office.com/IMAP.AccessAsUser.All`,
`https://outlook.office.com/SMTP.Send`. The access token lasts about an
hour. signond refreshes it with the refresh token whenever QMF asks for
credentials.

## Client id storage

`libsailfishkeyprovider` only reads keys encoded as XOR (with a random key) + base64 from
`storedkeys.d/*.ini`:

```
[encoding]
microsoft-mail/microsoft-mail-email/scheme=xor
microsoft-mail/microsoft-mail-email/key=<random>
[encodedkeys]
microsoft-mail/microsoft-mail-email/client_id=<base64>
```

Both the sign-in page and QMF's SSO credentials plugin look up
`storedKey("microsoft-mail", "microsoft-mail-email", "client_id")`. The
file's group is `privileged`, and those processes run in that group.
