---
layout: default
title: Overview
---

**sailfish-account-microsoft** adds a **Microsoft** account to
*Settings → Accounts → Add account* on Sailfish OS, so the stock **Mail** app
can read and send mail from personal Microsoft mailboxes again.

Microsoft switched off password sign-in for Outlook.com mail on 2024-09-16.
Since then the built-in *Microsoft Exchange* account no longer works for
personal addresses. This package signs in with OAuth2 instead and lets the
Mail app use IMAP and SMTP with XOAUTH2 tokens.

## Supported addresses

Any personal Microsoft mailbox:

- `@outlook.com`, `@hotmail.com`, `@live.com`, `@msn.com`
- their country variants: `@outlook.it`, `@hotmail.co.uk`, `@live.it`, ...

Not supported:

- **Work or school (Microsoft 365) accounts.** Use the built-in Exchange
  account for those.
- **Calendar and contacts.** Email only. Outlook.com has no CalDAV/CardDAV.

## Pages

Quickest: [install with an AI agent](agent.html) running on the phone,
which does the whole setup with you. Or step by step:

1. [Register the Entra application](setup.html): one time, needs an Entra directory
2. [Install and add the account](install.html)
3. [Sign-in time limits](time-limits.html): when sign-in fails with
   "Access grant not present"
4. [How it works](how-it-works.html)
5. [Troubleshooting](troubleshooting.html)

## Status

Version 0.1. Tested on a Jolla Phone with Sailfish OS 5.2.0.22. Source,
issues and releases are on
[GitHub](https://github.com/jussirantala/sailfish-account-microsoft).
Licensed under BSD-3-Clause.
