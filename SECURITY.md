# Security policy

Vigie runs as root and can change users, processes and services, so security reports are taken seriously.

## Supported versions

Only the **latest release** receives security fixes. Please check that the issue still happens with it before reporting.

## Reporting a vulnerability

**Please do not open a public issue.** Report it privately instead:

👉 [Open a private security advisory](https://github.com/nuageeee/vigie/security/advisories/new)

Please include:

- the Vigie version (`apt policy vigie`, or the release you downloaded) and your distribution;
- what an attacker can do, and under which conditions (local user, `sudo vigie`, a process name, a log line…);
- the steps to reproduce it, ideally on a test machine.

Reports in English or French are both welcome.

## What happens next

Vigie is maintained by one person, on evenings and weekends. You can expect:

- an acknowledgement within **7 days**;
- a fix, or an explanation of why it is not considered a vulnerability, as soon as possible after that;
- credit in the changelog and the advisory, if you want it.

## Scope

**In scope:** the Vigie code, the release pipeline (GitHub Actions, attestations), the APT repository and its signature.

**Out of scope, by design:** `sudo vigie` gives full root access (the built-in terminal `!` opens a root shell). Giving someone the right to run Vigie as root is giving them root. See the Security section of the [README](README.md#security).

## Verifying downloads

The APT repository is signed with GPG, and every release file comes with a SHA-256 checksum and a GitHub attestation. See [Installation](docs/en/installation.md).
