## ADDED Requirements

### Requirement: Project SHALL have an .editorconfig file at root
A `.editorconfig` file SHALL exist at the project root with formatting rules for all text file types used in the project.

#### Scenario: .editorconfig exists with correct rules
- **WHEN** the project is set up
- **THEN** a `.editorconfig` file SHALL exist at the project root containing rules for `.gd`, `.tscn`, `.tres`, `.json`, `.cfg`, `.py`, `.txt`, `.md`, `.yaml`, `.yml`, and `.toml` files

### Requirement: .editorconfig SHALL enforce LF line endings
The `root = true` section and all file-type sections SHALL specify `end_of_line = lf`.

#### Scenario: Editor creates new file with LF
- **WHEN** a developer creates a new file in an editor that supports .editorconfig
- **THEN** the file SHALL use LF line endings

### Requirement: .editorconfig SHALL enforce no trailing whitespace
All file-type sections SHALL specify `trim_trailing_whitespace = true`.

#### Scenario: Editor strips trailing whitespace on save
- **WHEN** a developer saves a file with trailing whitespace in an editor that supports .editorconfig
- **THEN** the trailing whitespace SHALL be automatically removed

### Requirement: .editorconfig SHALL enforce final newline
All file-type sections SHALL specify `insert_final_newline = true`.

#### Scenario: Editor ensures final newline on save
- **WHEN** a developer saves a file that lacks a final newline
- **THEN** a final newline SHALL be automatically inserted

### Requirement: .editorconfig SHALL specify indent style per file type
- `.gd` files: `indent_style = tab` (Godot convention)
- `.json`, `.cfg`, `.py`, `.tscn`, `.tres`: `indent_style = tab` (Godot convention)
- `.md`, `.txt`: `indent_style = space`
- `.yaml`, `.yml`: `indent_style = space`, `indent_size = 2`

#### Scenario: Editor uses correct indent style per file type
- **WHEN** a developer edits a `.gd` file
- **THEN** the editor SHALL insert tabs for indentation
- **WHEN** a developer edits a `.yaml` file
- **THEN** the editor SHALL insert 2 spaces for indentation
