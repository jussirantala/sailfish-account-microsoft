Name:       sailfish-account-microsoft
Summary:    Microsoft personal email account (Outlook/Hotmail/Live) with OAuth2
Version:    0.1
Release:    1
License:    BSD-3-Clause
BuildArch:  noarch
Requires:   jolla-settings-accounts
Requires:   nemo-qml-plugin-email
Requires:   libsailfishkeyprovider
Requires:   python3-base

%description
Adds a "Microsoft" account provider for personal Microsoft accounts
(outlook.com, hotmail.com, live.com, ...) using OAuth2 (XOAUTH2) for
IMAP and SMTP, via Sailfish Accounts & SSO and QMF.

Requires an Entra application registration (public client, PKCE, no
secret); see README.md. Store its client id as root with
microsoft-mail-set-client-id CLIENT_ID.

%prep
# sources live in the repository tree, nothing to unpack

%build
# QML + XML only, nothing to compile

%install
mkdir -p %{buildroot}/usr/share/accounts/providers
mkdir -p %{buildroot}/usr/share/accounts/services
mkdir -p %{buildroot}/usr/share/accounts/ui
install -m 644 settings/accounts/providers/microsoft-mail.provider %{buildroot}/usr/share/accounts/providers/
install -m 644 settings/accounts/services/microsoft-mail-email.service %{buildroot}/usr/share/accounts/services/
install -m 644 settings/accounts/ui/microsoft-mail.qml %{buildroot}/usr/share/accounts/ui/
install -m 644 settings/accounts/ui/microsoft-mail-settings.qml %{buildroot}/usr/share/accounts/ui/
install -m 644 settings/accounts/ui/microsoft-mail-update.qml %{buildroot}/usr/share/accounts/ui/
install -m 644 settings/accounts/ui/MicrosoftMailSettingsDisplay.qml %{buildroot}/usr/share/accounts/ui/
mkdir -p %{buildroot}/usr/bin
install -m 755 tools/microsoft-mail-set-client-id %{buildroot}/usr/bin/
install -m 755 tools/patch-jolla-signon-timeouts %{buildroot}/usr/bin/

%post
# Store the client id from the optional drop-in /etc/sailfish-account-microsoft/client_id
# with libsailfishkeyprovider (encoded drop-in in storedkeys.d, read by QMF and the setup page).
DROP=/etc/sailfish-account-microsoft/client_id
if [ -f "$DROP" ]; then
    /usr/bin/microsoft-mail-set-client-id "$(cat "$DROP")" || :
fi
exit 0

%postun
if [ "$1" = 0 ]; then
    rm -f /usr/share/libsailfishkeyprovider/storedkeys.d/microsoft-mail.ini
fi
exit 0

%files
%defattr(-,root,root,-)
/usr/share/accounts/providers/microsoft-mail.provider
/usr/share/accounts/services/microsoft-mail-email.service
/usr/share/accounts/ui/microsoft-mail.qml
/usr/share/accounts/ui/microsoft-mail-settings.qml
/usr/share/accounts/ui/microsoft-mail-update.qml
/usr/share/accounts/ui/MicrosoftMailSettingsDisplay.qml
/usr/bin/microsoft-mail-set-client-id
/usr/bin/patch-jolla-signon-timeouts
