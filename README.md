# sailfish-account-microsoft

Documentation: https://jussirantala.github.io/sailfish-account-microsoft/
(includes a copy-paste [prompt for an AI agent](https://jussirantala.github.io/sailfish-account-microsoft/agent.html)
that does the whole setup on the phone)

Native email for **personal** Microsoft accounts (outlook.com, hotmail.com,
live.com, live.it, ...) on Sailfish OS, using OAuth2 (XOAUTH2) for IMAP/SMTP.

Microsoft retired password ("basic") authentication for consumer mail on
2024-09-16; the built-in "Microsoft Exchange" account type no longer works
for personal accounts. This package adds a new **Microsoft** entry to
Settings → Accounts → Add account that signs in with OAuth2 and lets the
stock Mail app sync over IMAP/SMTP with XOAUTH2.

Works for any personal Microsoft mailbox: `@outlook.com`, `@hotmail.com`,
`@live.com`, `@msn.com` and their country variants (`hotmail.it`,
`live.it`, ...). Not for work/school (Microsoft 365) accounts — use the
built-in Exchange account for those.

Email only — no calendar or contacts (Outlook.com has no CalDAV/CardDAV;
that would need a Microsoft Graph sync plugin).

## How it works

- Sign-in runs through Sailfish Accounts & SSO (`signon-plugin-oauth2`,
  Microsoft flow + PKCE patches already in Sailfish OS) against
  `login.microsoftonline.com/consumers` — personal accounts only.
- The account's `imap4`/`smtp` service configuration is stored on the
  libaccounts account; QMF's libaccounts backend (`libaccounts_p.cpp`)
  exposes it as a mail account, and QMF's SSO credentials plugin fetches
  access tokens from signond (refresh included) for XOAUTH2.
- The OAuth2 client id is a **public client** (PKCE, no secret). It is
  stored once with `libsailfishkeyprovider` (see 2); the setup page and
  QMF (at sync time) both read it from there.

## 1. Register the Entra application (one time)

An Entra app registration must live in an Entra **directory (tenant)**. A
plain personal Microsoft account doesn't have one, so you need one of:

- a work or school directory where you're allowed to register apps
  (many organisations block this), or
- a directory of your own, for example by signing up for a free Azure
  account (asks for a card for verification).

The app's **audience** is what matters, not which directory hosts it: set
to personal accounts, it signs in any `@outlook.com` / `@hotmail.com` /
`@live.*` address. Note that the directory's admins can see, change or
delete the app; if they delete it, sign-in and sync stop working.

1. Go to https://entra.microsoft.com, switch to the directory you'll use →
   Identity → Applications → App registrations → New registration.
2. Name: anything (e.g. "Sailfish Mail").
3. Supported account types: **Personal Microsoft accounts only**.
4. Redirect URI: platform **Mobile and desktop applications** (public
   client, no secret), `https://ipv4.jolla.com/online/status.html`.
   Not **Web**: a Web redirect requires a client secret at the token step.
5. Register. Copy the **Application (client) ID**.
6. No client secret, no API permissions, no publisher verification needed
   (scopes are requested dynamically; consent shows an "unverified
   publisher" warning — acceptable).

## 2. Put the client id in place

The id is stored once, with `libsailfishkeyprovider`. Both the account setup
page (sign-in) and QMF's SSO credentials plugin (token refresh at sync time)
read it as `storedKey("microsoft-mail", "microsoft-mail-email", "client_id")`.

As root on the device, after installing the package:

```
devel-su microsoft-mail-set-client-id YOUR_CLIENT_ID
```

This writes `/usr/share/libsailfishkeyprovider/storedkeys.d/microsoft-mail.ini`
(group `privileged`, mode 0440). The library only reads xor+base64 encoded
keys (`[encoding]` scheme/key and `[encodedkeys]` entries); a plain
`client_id=` line is ignored. The drop-in is not touched by Sailfish OS
updates. The RPM `%post` runs the tool automatically if the id is in
`/etc/sailfish-account-microsoft/client_id` before installing.

## 3. Build / install

QML + XML + two Python tools (noarch). Download the RPM from the
[releases](https://github.com/jussirantala/sailfish-account-microsoft/releases)
page, or build it with the Sailfish SDK (`mb2 build`), then:

```
devel-su pkcon install-local sailfish-account-microsoft-*.noarch.rpm
devel-su microsoft-mail-set-client-id YOUR_CLIENT_ID
```

Then: Settings → Accounts → Add account → **Microsoft**, enter your
address, complete the Microsoft sign-in. Open the Mail app once.

Tapping the account in Settings → Accounts opens its settings (name,
signature, sync schedule, folders). Pull down for **Sync now**, **Update
sign in details** (sign in again) and **Delete account**.

## Sign-in time limits (optional patch)

Jolla's embedded sign-in ends silently after **5 minutes** (a timer in
`libjollasignonuiservice-qt5`) and again after **10 minutes** (the D-Bus call
timeout in `libjollasignontrampolineservice-qt5`, used by `jolla-signon-ui`).
When that happens the result is "Access grant not present" and no account,
even if you finish Microsoft's pages afterwards. A plain password + code
sign-in usually fits; a federated one (e.g. "Sign in with GitHub" + two-factor)
often does not.

`patch-jolla-signon-timeouts` (installed with the package, never run
automatically) rewrites those two constants in the installed libraries. It
only touches the exact aarch64 builds it knows (0.4.23, checked by SHA-256)
and can always restore the originals:

```
devel-su patch-jolla-signon-timeouts status
devel-su patch-jolla-signon-timeouts apply --minutes 60
systemctl --user restart jolla-signon-ui      # as the normal user
# then close Settings and add the account

devel-su patch-jolla-signon-timeouts restore  # undo
```

This is a local binary patch of Jolla's files; a system update replaces the
libraries (re-run it if needed). The proper fix belongs in Jolla's sign-in
service.

## Known limitations

- Tested on a Jolla Phone with Sailfish OS 5.2.0.22 (one `live.it`
  account). Other personal domains use the same endpoints and should work.
- Jolla's 5 / 10 minute sign-in limits (see above) are not configurable.
- Requires a Sailfish OS release whose `signon-plugin-oauth2` carries the
  Microsoft-flow / ExtraParams / PKCE patches (4.4+).

## License

BSD-3-Clause, see [LICENSE](LICENSE).
