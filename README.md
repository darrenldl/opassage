# Opassage

Fork of passage in OCaml with some enhancements

## High-level goals

- Provides git-based personal password management with multiple keys
  which can be a mix of encrypted-at-rest and unencrypted keys
    - Team secret management is not explicitly in scope.
- Provides resistance against malicious repository modification and access

## Technical requirements

- Secret value confidentiality against passive attacker
    - If an attacker has read-access of the repository, the secret values are
      not leaked
    - pass/passage already satisfies this requirement
- Secret value confidentiality against active attacker
    - If an attacker has read-write access to the repository, the secret values
      are not leaked even through continued usage
    - Not satisfieid out of the box in passage
- Secret name confidentiality against passive/active attacker
    - If an attacker has read-write access to the repository, the secret
      names/paths are not leaked even thorugh continued usage
    - Not satisfied in pass/passage if online git repo is used

## Design (WIP)

### Key pairs

- age key pairs are used for confidentiality
- minisign key pairs for authentication

### Structure

- Storage is divided into two directories:
    - `keys/` is offline/local to the machine and contains the age and minisign
      key pairs
    - `store/` is the Git-backed storage of entries, referred to as repository
      (repo for short) below
- RANDOM-ID consists of 10 ASCII digit and lower case characters
    - RANDOM-ID is purely to avoid (file) naming collision in file naming and
      has no significance on security

### Entry data

The following may appear in any directory `DIR`:

- `entry-RANDOM-ID.age`

### Metadata

The following may appear in any directory `DIR`:

- `.claims/`
    - Directory containing claim envelopes
- `.claims/claim-RANDOM-ID.envelope`
    - Claim envelope file, see sections "Envelope" and "Claim
      payload" for details
- `.age-recipients`
    - This contains the public keys to encrypt the files to for `DIR` and any further entries `DIR/**`
    - For a given file, if multiple parent directories contain `.age-recipients`,
      the closest `.age-recipients` take precedence.
    - For example, given entry `/A/B/SECRET`, if there exist `/A/.age-recipients` and `A/B/.age-recipients`,
      only `A/B/.age-recipients` is used during encryption of `/A/B/SECRET`
- `.lookup.age`
    - This contains the mapping from file system name to entry name for the
      immediate children in `DIR`

### Envelope

Design is based on [DSSE envelope design](https://github.com/dsse-lf/dsse/blob/master/protocol.md)

```
{
    "type": "BASE64(<TYPE>)",
    "payload": "PAE(<TYPE>, <PAYLOAD>)",
    "signatures": [
        {
            "keyid": "<SIGN_PUBKEY(SIGN_PRIKEY)>",
            "sig": "BASE64(SIGN(PAE(<TYPE>, <PAYLOAD>), SIGN_PRIKEY))"
        }
    ]
}
```

Functions and symbols:

(`PAE` below is a modified version of DDSEv1's "Pre-Authentication Encoding")

```
PAE(type, payload)  = LEN(BASE64(type))
                      + SP
                      + BASE64(type)
                      + SP
                      + LEN(BASE64(payload))
                      + SP
                      + BASE64(payload)
BASE64(s)           = Base64 encoding of s
+                   = concatenation
SP                  = ASCII space (0x20)
LEN(s)              = ASCII decimal encoding of byte length of s, with no leading zeros
SIGN_PUBKEY(prikey) = public key corresponding to the private key prikey for signing
SIGN_PRIKEY         = private key for signing
```

### Claim payload

Trust key

```
{
    "type": "trust_key",
    "issue_timestamp": "2026-12-12T11:22:33Z",
    "key_to_be_trusted": "<minisign public key to be trusted>"
}
```

Trust entry in directory `DIR`

```
{
    "type": "trust_entry",
    "issue_timestamp": "2026-12-12T11:22:33Z",
    "entry_masked_path": "<Masked full repo path to entry>",
    "blake2b_hash": "<BLAKE2b hash of entry file>",
}
```

TODO: fix blake2b digest size

Trust `.age-recipients` file in directory `DIR`

```
{
    "type": "trust_age_recipients_file",
    "issue_timestamp": "2026-12-12T11:22:33Z",
    "scope": "<Full repo path of DIR>",
    "blake2b_hash": "<BLAKE2b hash of .age-recipients file>"
}
```
