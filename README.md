# Your first reviewable Bicep deployment

Create a development storage account and its blob-service configuration. Learn the loop: build, preview, deploy and verify. Northstar Notes is fictional.

Companion material for [Stop Wrestling With ARM: Your First Useful Bicep Deployment](https://medium.com/@benceroth/building-better-azure-templates-a-beginners-guide-to-bicep-1505b049ce74). The complete template and scripts are already supplied. Start with local validation; the Azure deployment is an optional next step.

## Start here: validate without Azure

Install Azure CLI and Bicep 0.45.15 (`az bicep install --version v0.45.15`). No Azure login is needed for the first result. From this repository root, choose your shell:

```powershell
./scripts/00-offline-validate.ps1
```

```bash
./scripts/00-offline-validate.sh
```

Expect six PASS lines for SKU, HTTPS, TLS, anonymous-blob access and retention. The Bash helper also needs Python 3. The main template uses storage API `2025-06-01`; its generated ARM file is [here](arm/main.json).

A pass verifies the compiled declaration. It does not establish private networking or prove an Azure deployment. `allowBlobPublicAccess: false` disables anonymous blobs; it does not close authenticated public-endpoint access.

**Next:** run `break-it/run.ps1` or `break-it/run.sh` to see three expected compiler failures. Then use the optional live workflow below. It creates billable resources in a disposable group; finish with cleanup. Cloud samples are illustrative, not captured Azure results.

[Read the article](https://medium.com/@benceroth/building-better-azure-templates-a-beginners-guide-to-bicep-1505b049ce74) · [Troubleshooting](docs/troubleshooting.md)

## See the design

![Bicep compiles locally to ARM JSON, which is submitted to Azure Resource Manager. The deployed resource hierarchy is one storage account with its blobServices/default child.](docs/visuals/bicep-to-azure.png)

*Compilation happens locally; deployment happens in Azure. The blob service is a child of the storage account.*

Editable diagrams: [bicep to azure](docs/visuals/bicep-to-azure.svg).

<details>
<summary>Reference, additional experiments and validation</summary>

## Scenario

Northstar Notes (fictional) needs a development storage account for note attachments: West Europe, LRS, HTTPS only, TLS 1.2, no public blob access, deleted blobs retained 7 days. Resource group `rg-northstar-dev`, deployment `northstar-storage-v1`, name from `stnorthstar${uniqueString(resourceGroup().id)}`.

## Quickstart (offline, about 2 minutes, no Azure login, no cost)

Tested versions: **Azure CLI 2.84.0, Bicep CLI 0.45.15** (newer should work; CI pins Bicep v0.45.15). Windows PowerShell 5.1 / PowerShell 7 and bash.

```powershell
.\scripts\01-install-check.ps1      # versions (installs Bicep via az if missing)
.\scripts\00-offline-validate.ps1   # lint + build + assert TLS/HTTPS/public access/retention
```
```bash
./scripts/01-install-check.sh
./scripts/00-offline-validate.sh
```

You should see six `PASS` lines. The main template uses API version `2025-06-01`; no API-age warning is expected under the pinned compiler.

## Live path (opt-in, needs an Azure subscription)

Uses a throwaway resource group. **Always finish with cleanup.** Cost: one empty LRS account, cents while it exists.

| Step | PowerShell | bash | What it does |
|---|---|---|---|
| 1 | `scripts\01-install-check.ps1` | `scripts/01-install-check.sh` | Tools present |
| - | `az login` (+ `az account set --subscription <id>`) | same | You choose the subscription |
| 2 | `scripts\02-create-rg.ps1` | `scripts/02-create-rg.sh` | Create `rg-northstar-dev` |
| 3 | `scripts\03-what-if.ps1` | `scripts/03-what-if.sh` | Preview (expect 2 creates) |
| 4 | `scripts\04-deploy.ps1` | `scripts/04-deploy.sh` | Deploy `northstar-storage-v1` |
| 5 | `scripts\05-verify.ps1` | `scripts/05-verify.sh` | Assert live settings |
| - | `scripts\99-cleanup.ps1` | `scripts/99-cleanup.sh` | Delete the resource group |

Override defaults with environment variables `RESOURCE_GROUP`, `LOCATION`, `DEPLOYMENT_NAME`, `TEMPLATE_FILE`. Extra arguments to `03-what-if` / `04-deploy` are passed to `az`. Optionally use [`main.bicepparam`](main.bicepparam): `az deployment group what-if -g rg-northstar-dev --parameters main.bicepparam`.

> The live scripts and their `samples/` outputs have **not** been run against Azure by the repo author. Samples under [`samples/what-if/`](samples/what-if) and `samples/verify/` are **illustrative, hand-written**. `samples/measured-line-counts.txt` and `samples/arm-bicep-comparison.txt` are generated offline from the checked-in Bicep and compiled ARM JSON; `samples/measured-lint-output.txt` is captured linter output.

## Break it on purpose

[`docs/exercises.md`](docs/exercises.md): deploy twice (no change), change the SKU, flip public blob access, rename the account (create + orphan). Variants live in [`exercises/`](exercises). Read results with [`docs/what-if-reading-guide.md`](docs/what-if-reading-guide.md).

For a local, no-Azure failure-first run, see [`break-it/README.md`](break-it/README.md) and run `break-it\run.ps1` or `./break-it/run.sh`. The examples intentionally fail compilation; the runner passes when each expected diagnostic appears.

## Extend it

Try one small change at a time, then run the offline validation:

1. Parameterize the seven-day blob-retention setting as an `int` with a default of `7` and sensible `@minValue` / `@maxValue` decorators.
2. Add a `costCenter` string parameter and use it as a storage-account tag; keep the existing `environment` and `owner` tags.
3. Add a `storageAccountId` output based on the symbolic resource reference, then inspect the generated output with `az bicep build --file main.bicep --outfile arm/main.json`.

After each exercise, run `scripts/00-offline-validate.ps1` (PowerShell) or `./scripts/00-offline-validate.sh` (bash), then restore the starter file if you want to keep the repo unchanged.

## Layout

```
main.bicep              identical to the article's final file
main.bicepparam         optional parameter-file variant
bicepconfig.json        linter rules (errors on most; API-age rule is a warning)
arm/main.json           generated, committed ONLY for comparison
scripts/                00 offline-validate, 01-05 live loop, 99 cleanup, measure-lines (.ps1 + .sh)
exercises/              what-if variants of main.bicep
break-it/               intentionally invalid templates and expected diagnostics
docs/                   arm-vs-bicep, what-if guide, exercises, troubleshooting, CI setup
samples/                illustrative what-if + verify outputs; generated line comparison; captured lint output
.github/workflows/      validate.yml (offline, default), what-if.yml (opt-in, OIDC)
```

## Measured on this sample

`main.bicep` is 39 lines (35 non-blank); the generated `arm/main.json` is 68 lines. One small file, one tool version - not a benchmark. Details in [`docs/arm-vs-bicep.md`](docs/arm-vs-bicep.md).

Regenerate the committed measurements and source-to-ARM excerpt offline with `scripts/measure-lines.ps1` or `scripts/measure-lines.sh`. The output is stored in [`samples/measured-line-counts.txt`](samples/measured-line-counts.txt) and [`samples/arm-bicep-comparison.txt`](samples/arm-bicep-comparison.txt); this is compiler output, not an Azure `what-if`.

## Known limits

- Hardens only the storage account settings in the article; no network rules, private endpoints, diagnostics, encryption customisation or RBAC (those are later topics).
- The template uses storage API `2025-06-01` and Bicep 0.45.15. Use the default branch for the commands in this guide.
- what-if is a prediction, not an approval system; live-run outputs here are illustrative.
- Single resource group scope; no modules, environments or deployment pipeline (CI only validates; optional what-if never deploys).
- Not a cost or SKU recommendation.

## Where to go next

| Repo | What it covers |
|---|---|
| [lesson-bicep-modules](https://github.com/benceroth/lesson-bicep-modules) | Turn a growing template into a small module |
| [lesson-bicep-private-storage](https://github.com/benceroth/lesson-bicep-private-storage) | Close the public path to Azure Storage |

License: [MIT](LICENSE). Security: [SECURITY.md](SECURITY.md). Contributing: [CONTRIBUTING.md](CONTRIBUTING.md).

<sub>[Bence Roth](https://broth.hu/)</sub>

</details>
