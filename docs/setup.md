---
layout: default
title: Register the Entra application
---

[← Overview](./)

# Register the Entra application

Microsoft only lets registered applications request mail access. Each user
registers their own (free) application and stores its *client id* on the
phone. No client secret is involved: the app is a *public client* using PKCE.

Anyone with a personal Microsoft account can do this:

1. Open <https://entra.microsoft.com> and sign in with your Microsoft account.
   If asked, create a (free) directory.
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
