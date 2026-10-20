# Security Policy

## No secrets, no real identifiers

This repository must never contain credentials, connection strings, storage keys, tenant IDs or real subscription IDs. Samples use placeholders such as `<subscription-id>` and `stnorthstar<unique>`. The storage account name comes from `uniqueString(resourceGroup().id)`, not from a hand-picked or personal value.

CI authentication (optional `what-if.yml`) uses OIDC federated credentials, so no client secret is stored. The Azure identifiers it needs are repository *variables*, not committed files.

## Reporting a vulnerability or an accidental leak

Please open a private security advisory via the repository's **Security -> Report a vulnerability** page. Do not file a public issue for a suspected leak. If you find a real identifier or secret, report it and rotate it; do not rely on git history cleanup alone.

## Scope

This is a teaching sample. The Bicep file deliberately hardens a development storage account (HTTPS only, TLS 1.2, no public blob access, 7-day blob soft delete) but is not a complete production baseline: it has no network restrictions, no private endpoints and no diagnostic settings. See "Known limits" in the README.
