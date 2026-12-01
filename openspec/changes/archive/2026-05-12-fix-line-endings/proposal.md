## Why

AI tools (Claude, Cursor, etc.) have been modifying project files and introducing inconsistent line endings, trailing whitespace, and excessive blank lines. The project already has `.gitattributes` enforcing LF, but `core.autocrlf=true` on Windows causes working-tree CRLF mismatches on 7 tracked files. More critically, **158 out of 220 .gd files have trailing whitespace** and **55 have 3+ consecutive blank lines** — this is the main "换行符问题" the user is experiencing. No `.editorconfig` exists to prevent future regressions, and no pre-commit hooks enforce formatting rules.

## What Changes

- Normalize all tracked files with CRLF working-tree endings to LF (`config/*.json`, `config/excel_to_json.py`, `thanks_list.txt`)
- Normalize all untracked files with CRLF endings to LF (`indent_check.txt`, `openspec/changes/archive/*/tasks.md`, `rouge_slg_tmp.txt`)
- Strip trailing whitespace from all 158 affected .gd files
- Collapse 3+ consecutive blank lines to 2 in all 55 affected .gd files
- Add `.editorconfig` to enforce LF line endings, no trailing whitespace, final newline, and indent style across all text file types
- Add a pre-commit hook to automatically enforce line-ending and whitespace rules on every commit
- Fix `core.autocrlf` conflict: set to `input` (commit LF, checkout LF) to align with `.gitattributes`

## Capabilities

### New Capabilities
- `line-ending-normalization`: Normalize all existing files to LF line endings and strip trailing whitespace / excessive blank lines
- `editorconfig-enforcement`: Add `.editorconfig` with project-wide formatting rules to prevent future regressions
- `pre-commit-whitespace-guard`: Add a pre-commit hook that automatically fixes line endings and trailing whitespace on staged files

### Modified Capabilities
<!-- No existing specs to modify -->

## Impact

- **All .gd files** (220 total): trailing whitespace removal and blank line normalization
- **7 tracked files**: CRLF → LF conversion in working tree
- **3 untracked files**: CRLF → LF conversion
- **`.gitattributes`**: Already exists and correct, no changes needed
- **`.editorconfig`**: New file, affects all contributors' editors
- **`.git/hooks/pre-commit`**: New file, affects all commits
- **`core.autocrlf`**: Git config change from `true` to `input`
- **No functional code changes**: Pure formatting/whitespace normalization
- **No .tscn/.tres files affected**: Already clean (0 trailing whitespace found)
