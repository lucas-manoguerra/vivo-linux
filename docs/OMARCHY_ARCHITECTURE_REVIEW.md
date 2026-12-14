# Omarchy architecture review

This document records architectural patterns observed in the public
[Omarchy repository](https://github.com/omacom/omarchy) and how Vivo Linux may
adapt them. Omarchy is a reference, not a dependency: Vivo Linux keeps its own
desktop choices, package boundaries, hardware scope, and licensing decisions.

Review basis: Omarchy's `quattro` branch, especially
`docs/file-layout.md`, `docs/update-process.md`,
`docs/lifecycle-dispatch.md`, `agents/skills/migrations.md`,
`agents/skills/install-scripts.md`, and its `install/`, `default/`,
`config/`, `migrations/`, and `test/` trees.

## Patterns worth adopting

### 1. Make the repository layout explain the installed system

Omarchy documents which repository trees become installed files, which package
owns them, and which files are repository-only documentation or tests. It
separates runtime behavior from settings that must exist before account
creation.

For Vivo Linux, keep a similarly explicit map:

- `packaging/`: package recipes and package metadata.
- `desktop/`: source-controlled Niri and GPUi Shell defaults.
- `build/archiso/`: Live image profile and overlay.
- `scripts/`: build, validation, update, and maintenance commands.
- `docs/`: architecture, hardware support, installation, update contracts,
  and operational procedures.
- `tests/` or `scripts/test-*`: isolated validation that never touches a
  developer's host disks.

As the system grows, document the destination path and owning package for
every shipped file. Avoid ambiguous duplicate copies of defaults.

### 2. Separate static defaults from user provisioning

Omarchy distinguishes files seeded for new users through `/etc/skel` from
per-user finalization and explicit configuration resynchronization.

Vivo Linux already seeds the Live user's Niri and GPUi Shell defaults and the
system package deliberately avoids overwriting existing user configuration.
Preserve that non-destructive behavior. If later setup needs runtime work,
give it a separate, idempotent per-user command; do not make package upgrades
rewrite home directories.

A future explicit reset/resync command must be clearly destructive, opt-in,
and backed by tests. It must never be an implicit side effect of `pacman -Syu`.

### 3. Treat updates as a lifecycle, not just a pacman invocation

Omarchy's update design coordinates the package transaction, migrations,
hooks, state refresh, and restart/reboot decisions. It also defines behavior
when users bypass its preferred update command.

Vivo Linux should evolve from the current safe `pacman -Syu` wrapper in
stages:

1. Publish signed Vivo Linux packages and a signed pacman repository.
2. Make the normal update command perform a full system upgrade and report
   failures clearly.
3. Add versioned, idempotent migrations only when a package change genuinely
   requires transforming existing state.
4. Add post-update hooks with a documented contract and failure policy.
5. Detect when a reboot is required, without rebooting automatically.
6. Decide and document whether direct pacman upgrades are supported. Do not
   silently block them unless an equivalent recovery and bypass design exists.

The current updater does not yet provide a Vivo Linux repository, migrations,
or a post-update lifecycle. This review does not claim otherwise.

### 4. Use migrations for state transitions that packages cannot own

Omarchy's migrations are ordered, per-user, idempotent scripts with completion
markers under the user's state directory. They stop on real failures and are
tested through reusable commands rather than frozen one-shot migration files.

If Vivo Linux needs this, introduce a small migration runner with:
- monotonically ordered migration identifiers;
- per-user completion markers under `$XDG_STATE_HOME` (with a safe fallback);
- idempotence and explicit privilege boundaries;
- strict error handling and visible logs;
- tests against temporary homes and isolated roots.

Do not add a migration framework preemptively. First identify a real upgrade
that cannot be handled by package ownership or backward-compatible defaults.

### 5. Keep hardware-specific setup modular and detectable

Omarchy groups hardware setup into small leaves and dispatches them through a
central orchestrator using explicit hardware predicates. Its image-build flow
also distinguishes build-time work from work deferred until the target machine
boots.

For Vivo Linux, begin with read-only hardware detection and a documented
support matrix for the target ASUS VivoBook. Add narrowly scoped setup only
when tests or real hardware validation demonstrate a need. Do not import
Omarchy's model-specific tuning or power settings wholesale.

Any deferred first-boot setup must be safe to retry, must not require network
access unless explicitly declared, and must not touch storage layouts without
user consent.

### 6. Test contracts at multiple levels

Omarchy has separate shell, CLI, headless, VM, and acceptance test layers.
Vivo Linux can grow toward that model incrementally:

- static checks: shell syntax, ShellCheck, Niri config validation;
- package checks: metadata, payload paths, ownership and upgrade behavior;
- profile checks: archiso profile preparation and Live-user defaults;
- VM tests: boot the ISO, reach a graphical session, test networking,
  suspend/resume and basic peripherals;
- physical-hardware acceptance: only after explicit authorization.

The current CI validates package construction and isolated package operations,
including a signed repository sync, strict-signature client installation,
and rejection of unsigned packages and databases,
and prepares the archiso profile. It does not yet build or boot a complete ISO.

## Patterns not to copy blindly

- Omarchy's desktop is not Vivo Linux's desktop. Keep Niri + GPUi Shell.
- Omarchy's large command surface reflects a much broader product; do not
  create dozens of commands before Vivo Linux has corresponding features.
- Omarchy's package split is shaped by its installer and boot stack. Revisit
  Vivo Linux package boundaries only when the dependency graph requires it.
- Hardware-specific fixes, bootloader policy, snapshots, encryption, and
  security defaults need independent validation on our target hardware.
- Omarchy's license does not license its dependencies or third-party assets.
  Vivo Linux's MIT license applies only to material we own and license.

## Proposed next steps

Completed:

1. The CI now builds two package releases and verifies an isolated pacman
   upgrade from the older package to the newer one, including preservation of
   user and system custom Niri configuration.
2. [The Vivo Linux file-layout map](FILE_LAYOUT.md) documents current package
   ownership, Live image paths, provisioning, and repository-only sources.

Remaining priorities:

1. Define production hosting, signing-key custody, and trust bootstrap before
   publishing installable update channels. Repository assembly and strict
   client-side signature verification are already covered by CI.
2. Validate GPUi Shell's redistribution rights before packaging it.
3. Build and boot a complete Live ISO in a VM before any physical-device test.

