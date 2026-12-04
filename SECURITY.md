# Security

Please report vulnerabilities privately, through "Report a vulnerability" on the
repository's Security tab, not in a public issue.

Worth knowing:

- Accounts entered in the app (EMT Madrid) are stored unencrypted in the app's
  private storage. Use a password you do not use anywhere else. Android backups
  of the app are disabled; iOS device backups may include the data.
- Drivers are compiled into the app and see the user's account for their city.
  The host list is a guard against mistakes, not a sandbox.
- Packages built by CI for a pull request contain that pull request's code. Treat
  them as untrusted until it has been reviewed.
