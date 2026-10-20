# Reading a `what-if` result

> The outputs in [`samples/what-if/`](../samples/what-if) are **illustrative and hand-written**, not captured from a live run. Your own output will contain placeholders replaced by real IDs and often extra defaulted properties. Learn the symbols, not the exact text.

## Symbols

| Symbol | Meaning | Reaction |
|---|---|---|
| `+ Create` | Resource does not exist yet | Expected on a first deployment |
| `~ Modify` | Resource exists; properties will change | Read every changed property |
| `- Delete` | Resource will be removed | **Stop** unless you intended it |
| `= Nochange` | Declaration matches reality | Good - idempotence |
| `* Ignore` | Resource exists but is not in the template | Normal in incremental mode |
| `x NoEffect` / `! Deploy` | Informational / will be deployed, result unknown | Read the details |

## Three outputs to learn

### 1. Create (first deployment)
[`01-first-deploy.txt`](../samples/what-if/01-first-deploy.txt). Two creates: the account and its blob service. Check the property list matches your security requirements (TLS, public access, SKU).

### 2. Modify (a one-line change)
[`03-sku-change.txt`](../samples/what-if/03-sku-change.txt) and [`04-public-access-flip.txt`](../samples/what-if/04-public-access-flip.txt). A single property with `old => new`. Ask: is it in place or a replacement? Is it a cost or security decision?

### 3. No change
[`02-no-change.txt`](../samples/what-if/02-no-change.txt). Same file, same scope: nothing to do.

## Reviewer checklist
1. Is the **scope** (subscription and resource group in the `Scope:` line) the one you meant?
2. Count creates / modifies / deletes. Do they match the pull request description?
3. For each modify: old value, new value, consequence.
4. Any `Delete`? Do not deploy until you can explain it.
5. what-if is a **prediction** and can include noise ("false positive" note). It is not an approval system.
