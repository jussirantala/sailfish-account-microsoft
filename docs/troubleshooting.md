---
layout: default
title: Troubleshooting
---

[← Overview](./)

# Troubleshooting

**"Microsoft" isn't listed under Add account.**
Close Settings completely (swipe it away) and reopen it after installing.

**The sign-in page says "No client id is stored".**
Run `devel-su microsoft-mail-set-client-id YOUR_CLIENT_ID`.
See [setup](setup.html).

**Microsoft shows an error about the redirect URI or a client secret
(`AADSTS50011`, `AADSTS7000218`).**
In Entra, register the redirect URI under **Public client/native (mobile &
desktop)**, not *Web*. The URI is
`https://ipv4.jolla.com/online/status.html`.

**"Access grant not present", or nothing happens after the last Microsoft
page.**
The sign-in took longer than Jolla's limit. See
[sign-in time limits](time-limits.html).

**The account exists but no mail arrives.**
Open the account in Settings, check that it's switched on, then pull down
and choose **Sync**. If the account shows as signed out, pull down and
choose **Update log-in details**.

**Sign-in is slow.**
Microsoft's pages are heavy for the embedded browser. The email field is
pre-filled to save a step. Waiting for each page is normal; the time
limits are what matter.

## Logs

```
journalctl --user -f | grep -iE "oauth|signon|account"   # sign-in
journalctl --user -f -u messageserver5                    # mail sync
```

For detailed signond logs, set `LoggingLevel=2` in `/etc/signond.conf` and
restart signond. Logs at this level can contain one-time sign-in codes, so
turn it off again and delete the logs afterwards.
