# Security

Please report vulnerabilities privately, through "Report a vulnerability" on the
repository's Security tab, not in a public issue.

Worth knowing:

- City accounts (passwords and API keys) are encrypted with what the platform
  offers: AES-GCM under a key in the Android Keystore, the iOS Keychain (never
  moved to another device), or an owner-only collection in Sailfish Secrets. Accounts saved by version 0.1 development builds without
  this are moved there when first used. Desktop builds, meant for development,
  store them unencrypted. Encryption protects the stored data; the running app
  and its drivers still see the account. Android backups of the app are disabled.
- Home screen widgets read the same accounts. On iOS the app and the widget
  share a Keychain app group, and the items are readable once the device was
  unlocked after starting, so that the widget can load on a locked device. The
  list of saved stops is stored the same way; the widget keeps its last
  departures unencrypted in the app's private storage.
- Drivers are compiled into the app and see the user's account for their city.
  The host list is a guard against mistakes, not a sandbox.
- Packages built by CI for a pull request contain that pull request's code. Treat
  them as untrusted until it has been reviewed.
