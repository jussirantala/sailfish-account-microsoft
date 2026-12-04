---
layout: default
title: Register the Entra application
---

[← Overview](./)

# Register the Entra application

Microsoft only lets registered applications request mail access. Each user
registers their own application and stores its *client id* on the
phone. No client secret is involved: the app is a *public client* using PKCE.

## You need an Entra directory

An app registration has to live in an Entra **directory** (tenant). A
plain personal Microsoft account doesn't come with one, so use one of:

- **A work or school directory** where you're allowed to register apps.
  Many organisations turn this off for normal users.
- **A directory of your own**, for example by signing up for a free Azure
  account. Microsoft asks for a card for identity verification.

It doesn't matter which directory hosts the app. Its **audience** setting
(step 4 below) decides who can sign in, so an app in a work directory still
works for your personal `@hotmail.com` address.

Keep in mind that the directory's admins can see, change or delete the app.
If it's deleted, sign-in and mail sync stop until you register a new one
and [store its id](install.html#2-store-your-client-id).

## Register the app

1. Open <https://entra.microsoft.com>, sign in, and switch to the directory
   you'll use (your profile picture → *Switch directory*).
2. Go to **Identity → Applications → App registrations → New registration**.
3. **Name:** anything, for example `Sailfish Mail`.
4. **Supported account types:** *Personal Microsoft accounts only*.
5. **Redirect URI:** platform **Public client/native (mobile & desktop)**,
   URI `https://ipv4.jolla.com/online/status.html`.

   Do **not** choose *Web*. A Web redirect needs a client secret at the
   token step, and the sign-in then fails.
6. Click **Register** and copy the **Application (client) ID**, a value
   like `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`.

You don't need a client secret, API permissions or publisher verification.
The mail scopes are requested at sign-in. Microsoft's consent page then
shows an "unverified" app with your app name, which is expected.

Next: [Install and add the account](install.html)
