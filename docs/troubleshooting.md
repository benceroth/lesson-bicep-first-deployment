# Troubleshooting

## Offline (build / lint)

**`use-recent-api-versions` warning.** `main.bicep` uses `Microsoft.Storage/...@2023-05-01`, exactly as in the article. The linter (measured on Bicep 0.45.15) warns that this version is older than ~2 years ([output](../samples/measured-lint-output.txt)). It is a warning (the rule is set to `warning` in `bicepconfig.json`), so the build and CI pass. Treat it as a review prompt: moving to a newer API version is a deliberate change - re-run what-if and read the diff. The repo keeps the article's version so the listing stays identical.

**`A new Bicep release is available`.** Harmless. `az bicep upgrade` updates; CI pins `v0.45.15`. A different version changes the `metadata` block in generated JSON only.

**`az bicep` cannot download Bicep (proxy/offline).** Install once with network access: `az bicep install`, or point Azure CLI at a local binary (`az config set bicep.use_binary_from_path=true` with `bicep` on PATH).

**bash: `$'\r': command not found`.** A script was checked out with Windows line endings. `.gitattributes` forces LF for `*.sh`; re-checkout or run `dos2unix scripts/*.sh`.

**`Permission denied` running `./scripts/*.sh`.** Execute bit missing: `chmod +x scripts/*.sh` or run `bash scripts/03-what-if.sh`.

**PowerShell: running scripts is disabled.** `Set-ExecutionPolicy -Scope Process Bypass`, then run the script.

## Live path

**`Not signed in`.** `az login`; if you have several subscriptions: `az account set --subscription <id>` and confirm the `Subscription:` line each script prints.

**`ResourceGroupNotFound` on what-if.** Run `02-create-rg` first; group-scope what-if needs an existing group.

**`StorageAccountAlreadyTaken`.** Names are global. The default name derives from the resource group ID, so it is stable but not guaranteed free; if you hit it, set another `storageAccountName` (3-24 lowercase letters/digits).

**Region / quota / policy errors.** Try another region (`LOCATION=northeurope`; but note the default account name is stable per group, not per region), or check for an Azure Policy assignment that denies storage settings (the policy message names the assignment).

**Authorization errors.** You need Contributor (or equivalent) on the resource group.

**what-if shows `Delete` / replacement you did not expect.** Stop. Check subscription, resource group, parameter overrides.

**`AuthorizationFailed` in the optional CI workflow.** See [ci-what-if-setup.md](ci-what-if-setup.md).

## Cost

One `Standard_LRS` StorageV2 account with no data costs a negligible amount while it exists, but it is not free forever. Always run `99-cleanup`.
