# Break it on purpose

These are small, intentionally invalid Bicep files. Run the matching script from the repository root; it succeeds only when each file fails compilation with the expected diagnostic. No Azure login or deployment is involved.

| File | Expected compiler error | Fix |
|---|---|---|
| `01-type-mismatch.bicep` | `BCP033`: the integer `42` is not a string | Use a string value (or change the parameter type to match) and keep the output type consistent. |
| `02-missing-name.bicep` | `BCP035`: a storage account resource is missing required `name` | Add a valid `name`, such as a parameter or a deterministic expression. |
| `03-unresolved-symbol.bicep` | `BCP057`: `missingStorage` is not declared | Declare the storage account resource and reference its symbolic name in `parent`. |

Run from the repo root:

```powershell
.\break-it\run.ps1
```

```bash
./break-it/run.sh
```

The scripts require Azure CLI with Bicep available (`az bicep version`). They deliberately expect compiler errors; they do not deploy anything. A passing run confirms that the examples still fail for the documented reasons.
