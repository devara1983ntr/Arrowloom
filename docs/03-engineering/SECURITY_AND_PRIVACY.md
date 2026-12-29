# Security and Privacy

Status: Proposed unless a line says otherwise.

## Security

- No network, accounts, secrets or third-party plugins.
- Treat save and level files as untrusted input: size cap, schema, range checks.
- Never load user-provided scenes or resources.
- Keystore and passwords never enter Git; scan before every push.
- Publishing is not authorised at present (C-08); no token is read until it is.
- Any GitHub token stays outside the project folder, is passed by environment or standard input and is revoked after use.

## Privacy Policy Draft

Arrowloom by Jaya Prakash Sahu is designed to collect no personal data. Progress and settings stay on your device. The app has no ads, analytics, accounts or internet permission. Uninstalling or using Reset Progress removes the local data. Android system backup is turned off in the export settings; verify on the release build.

Before publishing: add a contact email chosen by the developer (unresolved, D-11) and host this page at a public URL. Play requires the URL and the Data safety form even though nothing is collected.
