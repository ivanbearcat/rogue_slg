## 1. Git Config Alignment

- [x] 1.1 Set `core.autocrlf=input` for the local repository (`git config core.autocrlf input`)
- [x] 1.2 Verify `.gitattributes` contains `* text=auto eol=lf` (already exists, just verify)

## 2. Normalize Line Endings (CRLF → LF)

- [x] 2.1 Convert 7 tracked files with CRLF working tree to LF: `config/boss_debuff.json`, `config/buff.json`, `config/debuff.json`, `config/dice_multiplier.json`, `config/excel_to_json.py`, `config/stage_info.json`, `thanks_list.txt`
- [x] 2.2 Convert 3 untracked files with CRLF to LF: `indent_check.txt`, `openspec/changes/archive/2026-05-06-coin-skill-shop-rework/tasks.md`, `rouge_slg_tmp.txt`
- [x] 2.3 Run `git add --renormalize .` to update the git index

## 3. Strip Trailing Whitespace from .gd Files

- [x] 3.1 Create and run a PowerShell script to strip trailing whitespace from all 158 affected .gd files (pattern: replace `[ \t]+\r?\n` with `\n` in each file)
- [x] 3.2 Verify trailing whitespace count is 0 after running the script

## 4. Collapse Excessive Blank Lines in .gd Files

- [x] 4.1 Create and run a PowerShell script to collapse 3+ consecutive blank lines to 2 in all 55 affected .gd files (pattern: replace `(\r?\n){3,}` with 2 newlines)
- [x] 4.2 Verify excessive blank line count is 0 after running the script

## 5. Add .editorconfig

- [x] 5.1 Create `.editorconfig` at project root with rules: `root=true`, `end_of_line=lf`, `trim_trailing_whitespace=true`, `insert_final_newline=true`, indent rules per file type (tab for .gd/.tscn/.tres/.json/.cfg, space for .md/.yaml/.yml)
- [x] 5.2 Verify `.editorconfig` is syntactically correct and covers all file types in the project

## 6. Add Pre-commit Hook

- [x] 6.1 Create `.git/hooks/pre-commit` script that: (a) gets list of staged text files, (b) strips trailing whitespace, (c) converts CRLF to LF, (d) re-stages modified files
- [x] 6.2 Make the hook executable
- [x] 6.3 Test the hook by staging a .gd file with trailing whitespace and CRLF, then verifying it gets auto-fixed

## 7. Verification

- [x] 7.1 Run `git ls-files --eol | findstr crlf` and verify no tracked files have CRLF in working tree
- [x] 7.2 Run trailing whitespace check on all .gd files and verify count is 0
- [x] 7.3 Run excessive blank line check on all .gd files and verify count is 0
- [x] 7.4 Verify `core.autocrlf` is set to `input`
- [x] 7.5 Verify `.editorconfig` exists and is valid
- [x] 7.6 Verify pre-commit hook exists and is executable
