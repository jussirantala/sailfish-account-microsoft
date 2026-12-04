// SPDX-License-Identifier: BSD-3-Clause
//
// "Sign in again" for a Microsoft mail account whose refresh token stopped
// working (Settings > Accounts > account > pull-down "Update log-in details",
// or the "credentials need update" notification).

import QtQuick 2.0
import Sailfish.Silica 1.0
import Sailfish.Accounts 1.0
import com.jolla.settings.accounts 1.0

AccountCredentialsAgent {
    id: root

    readonly property string clientId: keyProvider.storedKey("microsoft-mail", emailService, "client_id")
    readonly property string callbackUri: "https://ipv4.jolla.com/online/status.html"
    readonly property string emailService: "microsoft-mail-email"
    readonly property var scopes: [
        "offline_access",
        "https://outlook.office.com/IMAP.AccessAsUser.All",
        "https://outlook.office.com/SMTP.Send"
    ]

    property bool _started
    property bool _failed

    StoredKeyProvider {
        id: keyProvider
    }

    function _startUpdate() {
        if (_started || initialPage.status !== PageStatus.Active || account.status !== Account.Initialized) {
            return
        }
        if (clientId.length === 0) {
            _started = true
            root._failed = true
            initialPage.infoDescription = "No client id is stored. Run microsoft-mail-set-client-id as root (see README)."
            initialPage.state = "info"
            credentialsUpdateError("Missing client id")
            return
        }
        _started = true

        var address = account.configurationValues(emailService)["emailaddress"]
        var sessionData = {
            "ClientId": clientId,
            "Host": "login.microsoftonline.com",
            "AuthPath": "consumers/oauth2/v2.0/authorize",
            "TokenPath": "consumers/oauth2/v2.0/token",
            "ResponseType": "code",
            "Scope": scopes,
            "RedirectUri": callbackUri
        }
        if (address) {
            sessionData["ExtraParams"] = { "login_hint": address.toString() }
        }
        initialPage.prepareAccountCredentialsUpdate(account, root.accountProvider, emailService, sessionData)
    }

    Account {
        id: account
        identifier: root.accountId

        onStatusChanged: root._startUpdate()
    }

    initialPage: OAuthAccountSetupPage {
        onStatusChanged: root._startUpdate()

        // The page resets itself to "busy" when the sign-in view is removed after
        // an error; keep showing the error instead of "Updating account...".
        onStateChanged: {
            if (root._failed && state !== "info") {
                state = "info"
            }
        }

        onAccountCredentialsUpdated: {
            root.credentialsUpdated(root.accountId)
            root.goToEndDestination()
        }

        onAccountCredentialsUpdateError: {
            root._failed = true
            root.credentialsUpdateError(errorMessage)
        }

        onPageContainerChanged: {
            if (pageContainer == null) {
                cancelSignIn()
            }
        }
    }
}
