# Security

## Reporting a problem

Report a vulnerability in these packages, in the release tools or in the signing setup
privately, through GitHub's
[private vulnerability reporting](https://github.com/marsian83/mars-packages/security/advisories/new).
Please don't open a public issue for it.

## Signing keys

Every package and both package databases are signed, and Mars sets pacman to require it:
pacman refuses anything unsigned, or signed by a key its keyring doesn't trust. `mars-keyring`
adds the Mars key to that keyring.

Packages are signed by a subkey of an offline primary key. A second, standby signing subkey is
made with it, kept offline, and is in every `mars-keyring` from the start. If the active
subkey is lost or exposed, the primary key revokes it, and the standby subkey signs a new
`mars-keyring` carrying the revocation, which every machine can check because it already
knows the standby subkey. The packages are then signed again with the standby subkey
(`tools/add --resign`, then `tools/upload`), and from then on pacman rejects anything the old
subkey signed, the old databases included. A new standby subkey is made in the same step.
`mars-revoked` lists whole primary keys, for the case where the primary key itself has to be
replaced.
