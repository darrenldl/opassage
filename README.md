# Opassage

Fork of passage in OCaml with some enhancements

## High-level goals

- Provides git-based personal password management with multiple keys
  which can be a mix of encrypted-at-rest and unencrypted keys
    - Team secret management is not explicitly in scope.
- Provides resistance against malicious repository modification and access

## Technical requirements

- Entry value confidentiality against passive attacker
    - If an attacker has read-access of the repository, the secret values are
      not leaked
    - pass/passage already satisfies this requirement
- Entry value confidentiality against active attacker
    - If an attacker has read-write access to the repository, the secret values
      are not leaked even through continued usage,
      for instance, through modification of `.age-recipients` file
    - Not satisfieid out of the box in passage
- Entry name/path confidentiality against passive/active attacker
    - If an attacker has read-write access to the repository, the secret
      names/paths are not leaked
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

### Paths

- Unmasked paths
    - These are the original paths provided by users
- Masked paths
    - These are the at-rest paths on repo

### Metadata

The following appear only at repo root:

- `.path-mask-key.age`
    - Encrypted copy of `PATH_MASK_KEY` used to compute masked paths and entry IDs
    - See section "Directory path and entry name masking" for details

The following may appear in any masked directory `DIR`:

- `.claims/`
    - Directory containing claim envelopes
- `.claims/claim.ENVELOPE_ID.envelope`
    - Claim envelope file, see sections "Envelope" and "Claim
      payload" for details
- `.age-recipients`
    - This contains the public keys to encrypt the files to for `DIR` and any further entries `DIR/**`
    - For a given file, if multiple parent directories contain `.age-recipients`,
      the closest `.age-recipients` take precedence.
    - For example, given entry `/A/B/SECRET`, if there exist `/A/.age-recipients` and `/A/B/.age-recipients`,
      only `/A/B/.age-recipients` is used during encryption of `/A/B/SECRET`
- `.unmasked-path.age`
    - Encrypted copy of the unmasked path of `DIR`

### Directory path and entry name masking

Masking function:

```
MASK(PATH_MASK_KEY, dir_path) = HMAC(PATH_MASK_KEY, dir_path)
```

Example:

Suppose an entry `example.com/email/user0` is created, the corresponding
at-rest file tree then reads as follows:

- `<MASK(PATH_MASK_KEY, "example.com")>/`
    - `.unmasked-path.age` contains encrypted copy of text "example.com"
    - `<MASK(PATH_MASK_KEY, "example.com/email")>/`
        - `.unmasked-path.age` contains encrypted copy of text "example.com/email"
        - `<MASK(PATH_MASK_KEY, "example.com/email/user0)>.age`
        - `<MASK(PATH_MASK_KEY, "example.com/email/user0)>.unmasked-path.age` contains encrypted copy of text "example.com/email/user0"

Overall properties:

- Masking is cheap and stateless, allowing distributed use without reconcilation of bookkeeping data
- Unmasked path collisions surface as masked path collisions at repo/file system level
- Masked paths are coupled to the unmasked paths tightly, preventing
  undetected modifications of file tree

### Envelope

Design is based on [DSSE envelope design](https://github.com/dsse-lf/dsse/blob/master/protocol.md)

Given `TYPE`, `PAYLOAD` and `SIGN_PRIKEY`, we derive the envelope ID (`ENVELOPE_ID`)
and content as follows:

```
// ENVELOPE_ID is used in the suffix .ENVELOPE_ID.envelope
ENVELOPE_ID         = HASH(PAE(TYPE, PAYLOAD) + SIGN_PUBKEY(SIGN_PRIKEY))

CONTENT             =
    {
        "type": "<BASE64(TYPE)>",
        "payload": "<PAE(TYPE, PAYLOAD)>",
        "signature":
            {
                "pubkey": "<SIGN_PUBKEY(SIGN_PRIKEY)>",
                "sig": "<BASE64(SIGN(PAE(TYPE, PAYLOAD), SIGN_PRIKEY))>"
            }
    }
```

where

```
// PAE below is a modified version of DDSEv1's "Pre-Authentication Encoding"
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

Trust signing key

```
{
    "type": "trust_key",
    "issue_timestamp": "2026-12-12T11:22:33Z",
    "sign_pubkey_to_be_trusted": "<public key to be trusted>"
}
```

Trust `.path-mask-key.age` in repo root

```
{
    "type": "trust_repo_root_path_mask_key_age",
    "issue_timestamp": "2026-12-12T11:22:33Z",
    "digest_algo": "blake2b",
    "digest_size_bytes": 64,
    "digest": "<BLAKE2b hash of .path-mask-key.age file>"
}
```

Trust entry age file in directory `DIR`

```
{
    "type": "trust_entry",
    "issue_timestamp": "2026-12-12T11:22:33Z",
    "entry_masked_path": "<Masked repo path to entry>",
    "digest_algo": "blake2b",
    "digest_size_bytes": 64,
    "digest": "<BLAKE2b hash of entry age file>"
}
```

Trust `.age-recipients` file in directory `DIR`

```
{
    "type": "trust_age_recipients_file",
    "issue_timestamp": "2026-12-12T11:22:33Z",
    "masked_scope": "<Masked repo path of DIR>",
    "digest_algo": "blake2b",
    "digest_size_bytes": 64,
    "digest": "<BLAKE2b hash>"
}
```
