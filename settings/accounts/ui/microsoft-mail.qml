// SPDX-License-Identifier: BSD-3-Clause

import QtQuick 2.0
import Sailfish.Silica 1.0
import Sailfish.Accounts 1.0
import com.jolla.settings.accounts 1.0

AccountCreationAgent {
    id: root

    // Public OAuth2 client (PKCE, no secret) for personal Microsoft accounts.
    // The client id of your own Entra app (see README.md) is stored with
    // microsoft-mail-set-client-id; QMF reads the same key for token refresh.
    readonly property string clientId: keyProvider.storedKey("microsoft-mail", emailService, "client_id")
    readonly property string callbackUri: "https://ipv4.jolla.com/online/status.html"
    readonly property string emailService: "microsoft-mail-email"
    readonly property var scopes: [
        "offline_access",
        "https://outlook.office.com/IMAP.AccessAsUser.All",
        "https://outlook.office.com/SMTP.Send"
    ]

    property string _email

    StoredKeyProvider {
        id: keyProvider
    }
    property QtObject _accountSetup

    function _handleAccountCreated(accountId) {
        _accountSetup = accountSetupComponent.createObject(root, { "accountId": accountId })
        _accountSetup.done.connect(function() {
            accountCreated(accountId)
            // Leave the "Creating account" page; without this the flow never finishes.
            goToEndDestination()
        })
        _accountSetup.error.connect(function() {
            accountCreationError("Failed to finish account setup")
        })
    }

    initialPage: Dialog {
        id: setupDialog

        canAccept: addressField.text.indexOf("@") > 0
        acceptDestinationAction: PageStackAction.Push
        acceptDestination: oAuthComponent

        onAccepted: {
            root._email = addressField.text.trim().toLowerCase()
        }

        DialogHeader {
            id: header
            //% "Sign in"
            acceptText: qsTrId("settings-accounts-bt-sign_in")
        }

        Column {
            anchors.top: header.bottom
            anchors.topMargin: Theme.paddingLarge
            spacing: Theme.paddingLarge
            width: parent.width

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - x * 2
                wrapMode: Text.Wrap
                color: Theme.highlightColor
                text: "Enter your Microsoft account address (outlook.com, hotmail.com, live.com, ...) and sign in."
            }

            TextField {
                id: addressField
                x: Theme.horizontalPageMargin
                width: parent.width - x * 2
                label: "Email"
                placeholderText: "you@live.it"
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhEmailCharactersOnly
                EnterKey.iconSource: "image://theme/icon-m-enter-accept"
                EnterKey.onClicked: {
                    if (setupDialog.canAccept) {
                        setupDialog.accept()
                    }
                }
            }
        }
    }

    Component {
        id: oAuthComponent

        OAuthAccountSetupPage {
            id: oAuthPage

            property bool failed

            function showError(description) {
                failed = true
                if (description) {
                    infoDescription = description
                }
                //: Hint shown under a failed Microsoft sign-in
                infoExtraDescription = "If the sign-in took long, Jolla's sign-in view may have stopped waiting "
                        + "(5 minutes). Go back and try again; see the README for the optional time limit patch."
                state = "info"
            }

            // Jolla's page goes back to "busy" ("Creating account...") when the sign-in
            // view is removed after an error, which leaves the user stuck. Keep the error.
            onStateChanged: {
                if (failed && state !== "info") {
                    state = "info"
                }
            }

            Component.onCompleted: {
                // The accept destination is created before setupDialog.onAccepted
                // runs, so read the field here instead of root._email.
                root._email = addressField.text.trim().toLowerCase()
                if (root.clientId.length === 0) {
                    showError("No client id is stored. Run microsoft-mail-set-client-id as root (see README).")
                    return
                }
                var sessionData = {
                    "ClientId": root.clientId,
                    "Host": "login.microsoftonline.com",
                    "AuthPath": "consumers/oauth2/v2.0/authorize",
                    "TokenPath": "consumers/oauth2/v2.0/token",
                    "ResponseType": "code",
                    "Scope": root.scopes,
                    "RedirectUri": root.callbackUri,
                    // Pre-fill Microsoft's address field: Jolla's sign-in view gives up
                    // after 5 minutes, so every skipped page counts.
                    "ExtraParams": { "login_hint": root._email }
                }
                prepareAccountCreation(root.accountProvider, root.emailService, sessionData)
            }

            onAccountCreated: {
                root._handleAccountCreated(accountId)
            }

            onAccountCreationError: {
                showError("")
                root.accountCreationError(errorMessage)
            }
        }
    }

    Component {
        id: accountSetupComponent

        QtObject {
            id: accountSetup

            property int accountId
            property bool hasConfigured

            signal done()
            signal error()

            property Account newAccount: Account {
                identifier: accountSetup.accountId

                onStatusChanged: {
                    if (status === Account.Initialized || status === Account.Synced) {
                        if (!accountSetup.hasConfigured) {
                            accountSetup.configure()
                        } else {
                            accountSetup.done()
                        }
                    } else if (status === Account.Invalid && accountSetup.hasConfigured) {
                        accountSetup.error()
                    }
                }
            }

            function configure() {
                hasConfigured = true
                var svc = root.emailService

                // OAuth2 parameters, persisted for QMF's token refresh sessions.
                newAccount.setConfigurationValue(svc, "auth/oauth2/web_server/Host", "login.microsoftonline.com")
                newAccount.setConfigurationValue(svc, "auth/oauth2/web_server/AuthPath", "consumers/oauth2/v2.0/authorize")
                newAccount.setConfigurationValue(svc, "auth/oauth2/web_server/TokenPath", "consumers/oauth2/v2.0/token")
                newAccount.setConfigurationValue(svc, "auth/oauth2/web_server/ResponseType", "code")
                newAccount.setConfigurationValue(svc, "auth/oauth2/web_server/RedirectUri", root.callbackUri)
                newAccount.setConfigurationValue(svc, "auth/oauth2/web_server/Scope", root.scopes)

                // QMF service configuration, read by qmfclient's libaccounts backend.
                // XOAuth2 = QMail::XOAuth2Mechanism (4); Encrypt_SSL = 1; Encrypt_TLS = 2.
                newAccount.setConfigurationValue(svc, "imap4/servicetype", "source")
                newAccount.setConfigurationValue(svc, "imap4/server", "imap-mail.outlook.com")
                newAccount.setConfigurationValue(svc, "imap4/port", "993")
                newAccount.setConfigurationValue(svc, "imap4/encryption", "1")
                newAccount.setConfigurationValue(svc, "imap4/authentication", "4")
                newAccount.setConfigurationValue(svc, "imap4/username", root._email)

                newAccount.setConfigurationValue(svc, "smtp/servicetype", "sink")
                newAccount.setConfigurationValue(svc, "smtp/server", "smtp-mail.outlook.com")
                newAccount.setConfigurationValue(svc, "smtp/port", "587")
                newAccount.setConfigurationValue(svc, "smtp/encryption", "2")
                newAccount.setConfigurationValue(svc, "smtp/authentication", "4")
                newAccount.setConfigurationValue(svc, "smtp/username", root._email)
                newAccount.setConfigurationValue(svc, "smtp/smtpusername", root._email)
                newAccount.setConfigurationValue(svc, "smtp/address", root._email)

                // Credentials fetched through the SSO (signond) plugin.
                newAccount.setConfigurationValue(svc, "auth/plugin", "sso")

                // Account-level mail values (qmfclient reads these with the service selected).
                newAccount.setConfigurationValue(svc, "type", 8) // QMailMessage::Email
                newAccount.setConfigurationValue(svc, "emailaddress", root._email)
                newAccount.setConfigurationValue(svc, "canTransmit", true)
                newAccount.setConfigurationValue(svc, "signatureEnabled", true)

                newAccount.displayName = root._email
                newAccount.enabled = true
                newAccount.enableWithService(svc)
                newAccount.sync()
            }
        }
    }
}
