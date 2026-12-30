# Opassage

Fork of passage in OCaml with some enhancements

## High-level goals

- Provides git-based personal password management with multiple age keys
  which can be a mix of age-encrypted and unencrypted keys.
    - Team secret management is not explicitly in scope.
- Provides resistance against malicious repository modification and access
  through minisign keys.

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

### Metadata

#### Repo-wide metadata

The following are only stored in the root directory:

- `.claims/`
    - Directory containing claim envelopes
- `.claims/claim-RANDOM-ID.envelope`
    - Claim envelope file, see sections "Envelope and payload" and "Claim
      payload" for details
    - RANDOM-ID consists of 10 ASCII digit and lower case characters
    - RANDOM-ID is purely to avoid collision in file naming and has no impact
      on security

#### Directory level metadata

The following may be stored in any directory `DIR`:

- `.age-recipients`
    - This contains the public keys to encrypt the files to for `DIR` and any further entries `DIR/**`
    - For a given file, if multiple parent directories contain `.age-recipients`,
      the closest `.age-recipients` take precedence.
    - For example, given entry `/A/B/SECRET`, if there exist `/A/.age-recipients` and `A/B/.age-recipients`,
      only `A/B/.age-recipients` is used during encryption of `/A/B/SECRET`
- `.lookup.age`
    - This contains the mapping from file system name to entry name for the
      immediate children in `DIR`

### Envelope and payload

Design is based on [DSSE envelope design](https://github.com/dsse-lf/dsse/blob/master/protocol.md)

```
{
    "type": "<TYPE>",
    "payload": "PAE(<TYPE>, <PAYLOAD>)",
    "signatures": [
        {
            "keyid": "<MINISIGN_PUBKEY_1>",
            "sig": "<MINISIG_1>"
        },
        {
            "keyid": "<MINISIGN_PUBKEY_2>",
            "sig": "<MINISIG_2>"
        }
    ]
}
```

where

PAE is a simplified version of DDSEv1's "Pre-Authentication Encoding"

```
PAE(type, payload)  = LEN(type)
                      + SP
                      + type
                      + SP
                      + LEN(BASE64(payload))
                      + SP
                      + BASE64(payload)
BASE64(s)           = Base64 encoding of s
+                   = concatenation
SP                  = ASCII space (0x20)
LEN(s)              = ASCII decimal encoding of byte length of s, with no leading zeros
```

and signatures are made over `PAE(<TYPE>, <PAYLOAD>)`

### Claim payload

Trust claim

```
{
    "type": "trust",
    "issue_timestamp": "2026-12-12T11:22:33Z",
    "to_be_trusted": "<signing public key to be trusted>",
}
```

### Structure

Root directroy must contain `.age-recipients` file

Non-empty directories must contain `.lookup file
