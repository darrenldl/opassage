# Opassage

Fork of passage in OCaml with some enhancements

## High-level goals

- Provides git-based personal password management with multiple age keys
  which can be a mix of age-encrypted and unencrypted keys.
    - Team secret management is not explicitly in scope.
- Provides resistance against malicious repository modification and access.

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

### Metadata

Core metadata of a directory `DIR` are stored in the following files:

- `.age-recipients`
    - This follows the design from passage
    - This contains the public keys to encrypt the files to for `DIR` and any further entries `DIR/**`
    - For a given file, if multiple parent directories contain `.age-recipients`,
      the closest `.age-recipients` take precedence.
    - For example, given entry `/A/B/SECRET`, if there exist `/A/.age-recipients` and `A/B/.age-recipients`,
      only `A/B/.age-recipients` is used during encryption of `/A/B/SECRET`
- `.lookup.age`
    - This contains the mapping from file system name to entry name for the
      immediate children in `DIR`
- TODO: trust claims for adding new keys to the repo etc

### Structure

Root directroy must contain `.age-recipients` file

Non-empty directories must contain `.lookup file
