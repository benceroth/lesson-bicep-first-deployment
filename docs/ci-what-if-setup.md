# Optional: what-if on pull requests (OIDC)

`.github/workflows/what-if.yml` is **opt-in**. The default `validate.yml` needs no Azure access. This page describes the setup; it has not been exercised against a real tenant by the repo author, so treat the commands as a starting point.

1. Create an Entra ID app registration (or user-assigned managed identity) and a service principal.
2. Add a **federated credential** for this repository (subject e.g. `repo:benceroth/lesson-bicep-first-deployment:pull_request`).
3. Give the principal **Reader** on the subscription and the minimum needed to run what-if on the resource group (what-if needs read access plus `Microsoft.Resources/deployments/whatIf/action`; **Contributor** on the throwaway resource group is the simple way).
4. In the GitHub repo, add *variables* (not secrets; none are credentials): `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `AZURE_RESOURCE_GROUP`, and `ENABLE_WHATIF=true`.
5. Open a PR that touches `main.bicep`; the workflow comments the what-if result. It never deploys.

Do not commit the IDs. Do not add a client secret.

If you deploy from CI later, give each run a unique deployment name (for example `northstar-storage-${{ github.run_id }}`) so concurrent runs do not collide.
