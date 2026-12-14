# vivo-linux-keyring

This package recipe is deliberately not buildable without externally supplied,
reviewed public keyring material.

Before invoking `makepkg`, provide:

- `VIVO_KEYRING_SOURCE_DIR`: directory containing non-empty `vivo.gpg`,
  `vivo-trusted`, and `vivo-revoked` files.
- `VIVO_KEYRING_FINGERPRINT`: the approved full 40-character fingerprint,
  verified through an independent release channel.

The recipe runs `scripts/validate-vivo-keyring` from its pinned source tree
before installing any payload. It never generates keys, contains private key
material, embeds CI fixtures, or accepts a missing fingerprint.

Example (only after the production fingerprint and keyring are approved):

```sh
VIVO_KEYRING_SOURCE_DIR=/secure/reviewed/vivo-keyring \
VIVO_KEYRING_FINGERPRINT=FULL_40_CHARACTER_FINGERPRINT \
  makepkg --cleanbuild --syncdeps
```

The example fingerprint is intentionally not supplied. Do not use CI-generated
keys as release trust anchors. This package must not be added to an ISO or
production repository until key custody, independent fingerprint publication,
and release signing are approved.
