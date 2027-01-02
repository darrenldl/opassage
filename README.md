# Opassage

Fork of passage in OCaml with some enhancements

## Main differences

- Git commits are always signed, and remote commits are only merged after verification
- Automatically tries all usable private keys corresponding to public keys in `.age-recipients`
- Path masking at rest to hide entry names

## Design (WIP)

### Key pairs

- age key pairs are used for confidentiality
- SSH key pairs for commit signing

### Local directory structure

- `age/` is offline and local to the machine and contains the age key pairs
- `ssh/` is offline and local to the machine and contains the SSH key pairs and
  `allowed_signers`
- `store/` is the Git repo storage of entries

### Metadata

The following appear only at repo root:

- `.path-mask-key.age`
    - Encrypted copy of `PATH_MASK_KEY` used to compute masked paths and entry IDs
    - See section "Directory path and entry name masking" for details

The following may appear in any masked directory `DIR`:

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
- Masked paths are coupled to the unmasked paths tightly
    - As Git signed commits already addresses the integrity concern of the
      store as a whole, this property is more useful as a guard against
      confusion and accidental misuse than a security measure
