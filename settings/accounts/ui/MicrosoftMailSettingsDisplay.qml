// SPDX-License-Identifier: BSD-3-Clause
//
// Settings for a Microsoft (personal) mail account: account name/enable switch,
// email details and email sync schedule. Email-only subset of the stock
// GoogleSettingsDisplay.

import QtQuick 2.0
import Sailfish.Silica 1.0
import Sailfish.Accounts 1.0
import com.jolla.settings.accounts 1.0
import Nemo.Configuration 1.0
import org.nemomobile.systemsettings 1.0

StandardAccountSettingsDisplay {
    id: root

    readonly property string emailService: "microsoft-mail-email"
    property bool isNewAccount

    property bool _signatureEnabled: true
    property string _signature
    property string _yourName
    property bool _pushCapable

    function _saveEmailDetails() {
        account.setConfigurationValue(emailService, "signatureEnabled", _signatureEnabled)
        account.setConfigurationValue(emailService, "signature", _signature)
        account.setConfigurationValue(emailService, "fullName", _yourName)
        if (_pushCapable) {
            account.setConfigurationValue(emailService, "imap4/pushFolders", "INBOX")
        }
        if (folderSyncSettings.item) {
            account.setConfigurationValue("", "folderSyncPolicy", folderSyncSettings.item.policy)
        }
    }

    function _populateEmailDetails() {
        var serviceSettings = account.configurationValues(emailService)
        var accountGeneralSettings = account.configurationValues("")
        if (serviceSettings["signature"]) {
            signatureField.text = serviceSettings["signature"]
        }
        signatureEnabledSwitch.checked = serviceSettings["signatureEnabled"] !== false
        root._signatureEnabled = signatureEnabledSwitch.checked
        if (serviceSettings["fullName"]) {
            yourNameField.text = serviceSettings["fullName"]
        }
        _pushCapable = parseInt(serviceSettings["imap4/pushCapable"])
        if (!root.isNewAccount && folderSyncSettings.item) {
            folderSyncSettings.item.setPolicy(accountGeneralSettings["folderSyncPolicy"])
        }
    }

    settingsModified: true
    onAboutToSaveAccount: {
        _saveEmailDetails()
        if (settingsLoader.anySyncOptionsModified()
                || (emailSchedule.syncOptions && emailSchedule.syncOptions.modified)) {
            settingsLoader.updateAllSyncProfiles()
        }
    }

    StandardAccountSettingsLoader {
        id: settingsLoader

        account: root.account
        accountProvider: root.accountProvider
        accountManager: root.accountManager
        autoEnableServices: root.autoEnableAccount

        onSettingsLoaded: {
            var emailOptions = allSyncOptionsForService(root.emailService)
            for (var profileId in emailOptions) {
                emailSchedule.syncOptions = emailOptions[profileId]
                break
            }
            root._populateEmailDetails()
        }
    }

    SectionHeader {
        //: Email details, note this is a section, should mention 'email' here
        //% "Email details"
        text: qsTrId("settings-accounts-la-details_email_google")
    }

    TextField {
        id: yourNameField

        inputMethodHints: Qt.ImhNoPredictiveText
        //% "Your name"
        label: qsTrId("components_accounts-la-genericemail_your_name")
        onTextChanged: root._yourName = text
    }

    TextSwitch {
        id: signatureEnabledSwitch

        checked: true
        //% "Include signature"
        text: qsTrId("settings-accounts-la-include_email_signature")
        onCheckedChanged: root._signatureEnabled = checked
    }

    TextArea {
        id: signatureField

        width: parent.width
        textLeftMargin: Theme.itemSizeExtraSmall
        //% "Write signature here"
        placeholderText: qsTrId("settings-accounts-ph-email_signature")
        text: {
            if (settingsConf.default_signature_translation_id
                    && settingsConf.default_signature_translation_catalog) {
                var translated = Format.trId(settingsConf.default_signature_translation_id,
                                             settingsConf.default_signature_translation_catalog)
                if (translated && translated != settingsConf.default_signature_translation_id)
                    return translated
            }
            //% "Sent from my %1 device"
            return qsTrId("settings_email-la-email_default_signature")
                .arg(aboutSettings.baseOperatingSystemName)
        }
        onTextChanged: root._signature = text
    }

    SectionHeader {
        //% "Email sync"
        text: qsTrId("settings-accounts-la-email_sync")
    }

    SyncScheduleOptions {
        id: emailSchedule

        property QtObject syncOptions

        schedule: syncOptions ? syncOptions.schedule : null
        isAlwaysOn: syncOptions ? syncOptions.syncExternallyEnabled : false
        showAlwaysOn: root._pushCapable
        intervalModel: EmailIntervalListModel {}
        enabled: root.accountEnabled

        onAlwaysOnChanged: {
            syncOptions.syncExternallyEnabled = state
        }
    }

    Loader {
        width: parent.width
        height: item ? item.height : 0
        sourceComponent: (emailSchedule.syncOptions
                          && emailSchedule.syncOptions.schedule.enabled
                          && emailSchedule.syncOptions.schedule.peakScheduleEnabled) ? emailPeakOptions : null
        Component {
            id: emailPeakOptions

            PeakSyncOptions {
                schedule: emailSchedule.syncOptions.schedule
                showAlwaysOn: root._pushCapable
                intervalModel: EmailIntervalListModel {}
                offPeakIntervalModel: EmailOffPeakIntervalListModel {}
            }
        }
    }

    Loader {
        // FolderSyncSettings availability depends on email packages being installed
        id: folderSyncSettings

        width: parent.width
        source: "FolderSyncSettings.qml"
        onLoaded: {
            item.accountId = Qt.binding(function() { return root.accountId })
            item.active = Qt.binding(function() { return !root.isNewAccount })
            item.enabled = Qt.binding(function() { return root.accountEnabled })
        }
    }

    ConfigurationGroup {
        id: settingsConf

        path: "/apps/jolla-settings"

        property string default_signature_translation_id
        property string default_signature_translation_catalog
    }

    AboutSettings {
        id: aboutSettings
    }
}
