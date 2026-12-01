## ADDED Requirements

### Requirement: Pre-commit hook SHALL exist and be executable
A `.git/hooks/pre-commit` script SHALL exist and be executable. It SHALL run automatically before every commit.

#### Scenario: Pre-commit hook runs on commit
- **WHEN** a developer runs `git commit`
- **THEN** the pre-commit hook SHALL execute before the commit is finalized

### Requirement: Pre-commit hook SHALL strip trailing whitespace from staged files
The hook SHALL detect all staged `.gd`, `.json`, `.cfg`, `.py`, `.txt`, and `.md` files and strip trailing whitespace from each line.

#### Scenario: Staged .gd file with trailing whitespace is auto-fixed
- **WHEN** a developer commits a `.gd` file containing trailing whitespace
- **THEN** the pre-commit hook SHALL strip the trailing whitespace and re-stage the file before the commit proceeds

### Requirement: Pre-commit hook SHALL convert CRLF to LF in staged files
The hook SHALL detect CRLF line endings in staged text files and convert them to LF.

#### Scenario: Staged file with CRLF is auto-fixed
- **WHEN** a developer commits a file containing CRLF line endings
- **THEN** the pre-commit hook SHALL convert CRLF to LF and re-stage the file before the commit proceeds

### Requirement: Pre-commit hook SHALL NOT block commits
The hook SHALL automatically fix issues and re-stage files. It SHALL NOT exit with a non-zero status code for whitespace/line-ending issues. If the hook fails to process a file for unexpected reasons, it SHALL log a warning but allow the commit to proceed.

#### Scenario: Hook fixes issues and allows commit
- **WHEN** the hook detects and fixes trailing whitespace or CRLF in staged files
- **THEN** the commit SHALL proceed successfully with the fixed content

### Requirement: Pre-commit hook SHALL skip binary files
The hook SHALL only process files with text-compatible extensions (`.gd`, `.tscn`, `.tres`, `.json`, `.cfg`, `.py`, `.txt`, `.md`, `.yaml`, `.yml`, `.toml`). Binary files (`.png`, `.ogg`, `.import`, etc.) SHALL be skipped.

#### Scenario: Binary file in staging area is not modified
- **WHEN** a `.png` file is staged for commit
- **THEN** the pre-commit hook SHALL NOT attempt to read or modify it
