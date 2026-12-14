# Signed pacman repository

## Status

The repository assembly tool and its isolated test are implemented. CI creates
an ephemeral signing key, builds a repository from the CI package, verifies
package and database signatures, and exercises installation through a real
pacman client using an isolated root and keyring with strict signature checks.

**There is no public Vivo Linux package repository yet.** No signing key,
fingerprint, URL, production trust configuration, or publication workflow has
been created. The test key is generated temporarily in CI and destroyed with
the runner.

## Trust and signing model

Arch Linux pacman verifies OpenPGP signatures against keys trusted in the
local pacman keyring. A repository database signature and package signatures
are distinct checks. Vivo Linux intends to require both for its own repository;
it must never use `TrustAll` or disable signature checking.

- The release signing key must be generated and held outside GitHub source.
- The private key must not be stored in this repository, an ISO, a package, or
  a public CI artifact.
- The public key and its full fingerprint must be distributed independently
  and verified by users before trust is established.
- A future keyring package may ship only the public key and a reviewed
  `pacman-key` trust procedure. It must not silently establish trust in an
  unverified key.
- Key rotation and revocation must be documented before production release.
- CI uses a throwaway key only to test the mechanics; it is not a Vivo Linux
  release identity.

Arch references:
- [Pacman package signing](https://wiki.archlinux.org/title/Pacman/Package_signing)
- [pacman.conf(5): signature policy](https://man.archlinux.org/man/pacman.conf.5.en)
- [repo-add(8): database signing and package signatures](https://man.archlinux.org/man/repo-add.8)

El diseño de bootstrap, keyring package, autenticación de ISO y rotación de
claves está especificado en [TRUST_BOOTSTRAP.md](TRUST_BOOTSTRAP.md). No se
creará el paquete keyring ni se habilitará el repositorio hasta aprobar la
identidad de producción y su huella completa.

## Build a local signed repository

On an Arch Linux build host, install `pacman` (for `repo-add`) and
`gnupg`. Build packages first using the reviewed PKGBUILDs. Then provide a
signing key already present in the local GPG secret keyring:

```sh
scripts/build-pacman-repo ./packages ./vivo-repo FULL_KEY_FINGERPRINT
```

The package directory must contain one or more `.pkg.tar.zst` files. The
output directory must not already exist. The tool:

1. copies package artifacts into a new staging directory;
2. signs each package with a detached OpenPGP signature;
3. creates the `vivo.db.tar.zst` repository database and signs it;
4. verifies all signatures locally;
5. moves the complete staging directory into the requested new output path.

It refuses to overwrite an existing output directory. It does not upload,
publish, configure pacman, import keys, or modify the host package database.
The signing key is selected explicitly; there is no implicit default-key
fallback.

CI tests this flow with an ephemeral Ed25519 signing key and a real package
artifact. It exports only the temporary public key into a separate pacman
keyring, explicitly locally-signs the fingerprint, synchronizes the signed
database, and installs the package with `SigLevel = Required TrustedOnly`
into a temporary root. Negative controls also confirm that pacman rejects an
unsigned package and an unsigned repository database. This tests the client trust and installation path; it
does not establish production key custody, public-key distribution, or a
production repository endpoint.

## Intended client configuration (not enabled yet)

Once a production key and repository endpoint exist, the eventual configuration
will be equivalent to:

```ini
[vivo]
SigLevel = Required TrustedOnly
Server = https://packages.example.invalid/$arch
```

The example hostname is deliberately nonfunctional. Do not add it to
`pacman.conf`. The production client must trust the independently verified
Vivo Linux public key and require both package and database signatures.

## Publication requirements

Do not publish or enable the repository until all of these are completed:

1. Decide the hosting provider and stable HTTPS endpoint.
2. Generate the production signing key offline; document fingerprint,
   custody, backup, expiry, rotation, and revocation.
3. Establish an independently verifiable public-key distribution path.
4. Build packages in a clean Arch environment from reviewed immutable sources.
5. Sign packages and database; verify them from a clean client keyring.
6. Publish to a versioned staging path, verify downloads, then switch the
   public index/database atomically. Never expose a half-written database.
7. Test fresh installation and upgrades from the previous published state.
8. Publish recovery instructions and a process for a compromised signing key.

GitHub Actions artifacts are useful for CI evidence but are not a production
package repository or a substitute for release signing-key custody.
