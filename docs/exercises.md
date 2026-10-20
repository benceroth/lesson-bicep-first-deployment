# Exercises: break it on purpose

Prerequisite: the live path in the [README](../README.md) (resource group created, `main.bicep` deployed once). Use a throwaway resource group and run `99-cleanup` when you finish.

> **Status of the expected results.** The "expected" what-if outcomes below follow ARM's documented behaviour and are shown as hand-written samples in [`samples/what-if/`](../samples/what-if). They have **not** been captured from a live run by the repository author. Compare them with your own output; if they differ, your output wins - open an issue. Everything that needs Azure is opt-in.

The exercise variants in [`exercises/`](../exercises) compile offline (CI builds them), and differ from `main.bicep` by only the lines marked `CHANGED`.

Run what-if against a variant with:

```powershell
$env:TEMPLATE_FILE = 'exercises\02-sku-change.bicep'; .\scripts\03-what-if.ps1; $env:TEMPLATE_FILE = $null
```
```bash
TEMPLATE_FILE=exercises/02-sku-change.bicep ./scripts/03-what-if.sh
```

## 1. Deploy twice -> no changes (idempotence)

1. `04-deploy` (first time, or if already done).
2. `03-what-if` again with the unchanged `main.bicep`.

**Expected:** every resource is `= Nochange` ([sample](../samples/what-if/02-no-change.txt)). No state file was consulted; ARM compared the declaration with Azure.
**Think:** what *would* change this result? (Someone editing the account in the portal - drift. what-if would then show a `~ Modify` restoring the declared value.)

## 2. Change the SKU -> modify or replace

Run what-if with `exercises/02-sku-change.bicep` (`Standard_LRS` -> `Standard_GRS`).

**Expected:** `~ Modify` on the storage account with `sku.name: "Standard_LRS" => "Standard_GRS"` ([sample](../samples/what-if/03-sku-change.txt)). Some SKU moves are not allowed in place; if your output says otherwise, read it carefully before deploying.
**Think:** a one-line diff that also raises the price.
**Do not** deploy unless you want to pay for GRS; cleanup removes it anyway.

## 3. Flip public blob access -> see the diff

Run what-if with `exercises/03-public-access.bicep`.

**Expected:** `~ Modify` with `properties.allowBlobPublicAccess: false => true` ([sample](../samples/what-if/04-public-access-flip.txt)).
**Think:** this passes `az bicep build` and lint. Only a human reading the diff stops it. **Preview only - do not deploy.**

## 4. Rename the account -> create + orphan

```powershell
.\scripts\03-what-if.ps1 --parameters storageAccountName=stnorthstar<some-new-unique-name>
```
```bash
./scripts/03-what-if.sh --parameters storageAccountName=stnorthstar<some-new-unique-name>
```
(Names: 3-24 chars, lowercase letters and digits, globally unique.)

**Expected:** two `+ Create` entries for the new name and **no `- Delete`** for the old account ([sample](../samples/what-if/05-rename-orphan.txt)).
**Think:** the deployment mode is *incremental*: resources absent from the template are left alone. The old account would remain and keep costing money. Cleanup is a separate, deliberate step (here: `99-cleanup` deletes the whole resource group).

## Offline mini-exercise (no Azure needed)

Edit `main.bicep` locally: add an unused `param foo string`. Run `scripts/00-offline-validate.*`. The linter rule `no-unused-params` is set to `error` in `bicepconfig.json`, so you will see lint fail. Revert with `git checkout main.bicep` afterwards.
