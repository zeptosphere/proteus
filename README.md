> **Retired — 20 December 2026.**
>
> Proteus is no longer maintained. The Quickstart and the Library now provision with plain JSON
> applied by standard-library Python (`starter-space/provision.py` in Quickstart, `tools/provision.py`
> in the Library). No new environment should use Proteus. This repository is kept read-only for
> history; `v1.0.0` is the final release.

# Proteus

Proteus deploys a script into an entity space: it creates and merges objects, their classes, their
relationships and their hooks, and it does so idempotently — running the same script twice changes
nothing the second time.

It was called the Mixer, and its scripts were `.mix` files. Both names are retired: the tool is
Proteus and a script is a `.proteus` file.

## Use

```
node proteus.js space.proteus http://127.0.0.1:5070 --key=dev-key-123
node proteus.js space.proteus https://host --auth=auth.json     # client credentials
```

| flag | what it does |
| --- | --- |
| `--key=<key>` | the write credential of a space that uses an API key |
| `--auth=<file>` | client credentials, for a protected space |
| `--script=<name>` | the name recorded for this run |
| `--no-record` | do not leave a Deployment object in the space |
| `--take-ownership` | overwrite objects owned by another script |
| `--dry-run` | report what would change and write nothing |

## What a script says

A `.proteus` script is a list of declarations: `ensure` an object, `class`, `function`, `hook`, `event`.
The conventions — how to write one, what an instruction may contain, and what the tool refuses to do —
are in [PROTEUS.md](PROTEUS.md).

## Where it came from

Built for Zeptosphere, and released here so that the Quickstart and the Library can depend on
a version rather than on a copy. The earlier repository `zeptosphere/provisioning` held one copy of it.
