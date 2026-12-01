## ADDED Requirements

### Requirement: All text files SHALL use LF line endings
All text files in the project (`.gd`, `.tscn`, `.tres`, `.json`, `.cfg`, `.py`, `.txt`, `.md`, `.yaml`, `.yml`, `.toml`) SHALL use LF (`\n`) line endings in both the git index and the working tree. No file SHALL contain CRLF (`\r\n`) sequences.

#### Scenario: Tracked files with CRLF in working tree are normalized
- **WHEN** a tracked file has CRLF line endings in the working tree but LF in the index
- **THEN** the file SHALL be converted to LF line endings in the working tree

#### Scenario: Untracked files with CRLF are normalized
- **WHEN** an untracked text file contains CRLF line endings
- **THEN** the file SHALL be converted to LF line endings

### Requirement: All .gd files SHALL have no trailing whitespace
Every line in every `.gd` file SHALL end with the newline character only. No line SHALL have trailing spaces or tabs before the newline.

#### Scenario: .gd file with trailing whitespace is cleaned
- **WHEN** a `.gd` file contains lines with trailing spaces or tabs
- **THEN** those trailing whitespace characters SHALL be removed

### Requirement: All .gd files SHALL have at most 2 consecutive blank lines
No `.gd` file SHALL contain 3 or more consecutive blank lines. Sequences of 3+ blank lines SHALL be collapsed to exactly 2 blank lines.

#### Scenario: .gd file with excessive blank lines is normalized
- **WHEN** a `.gd` file contains 3 or more consecutive blank lines
- **THEN** those blank lines SHALL be collapsed to exactly 2 consecutive blank lines

### Requirement: Git config SHALL align with .gitattributes
The `core.autocrlf` git config SHALL be set to `input` to align with the `.gitattributes` `eol=lf` policy. This ensures LF on checkout and LF on commit.

#### Scenario: core.autocrlf is set to input
- **WHEN** the normalization script runs
- **THEN** `core.autocrlf` SHALL be set to `input` for the local repository

### Requirement: Git index SHALL be renormalized after working tree fixes
After all working tree files are normalized, `git add --renormalize .` SHALL be run to ensure the git index is consistent with the `.gitattributes` rules.

#### Scenario: Git index reflects normalized files
- **WHEN** all working tree files have been converted to LF
- **THEN** `git add --renormalize .` SHALL be executed to update the index
