# Draft: Makefile Refactor to Use filelist.f

## Requirements (confirmed)
- Change `make sim` to use `filelist.f` instead of `XRUN_OPTS` for include directories and `RTL_FILES`/`TB_FILES` for source files
- Move all `-incdir` directives from Makefile into `filelist.f` (Option B)

## Scope Boundaries
- INCLUDE:
  - Modify `filelist.f` to add +incdir directives
  - Modify Makefile `sim` and `sim_gui` targets to use `-f filelist.f`
  - Remove `RTL_FILES` and `TB_FILES` variables from Makefile
  - Remove `-incdir` directives from `XRUN_OPTS`

- EXCLUDE:
  - No changes to simulation functionality
  - No changes to other Makefile targets (waves, cov, clean, etc.)
  - No changes to actual RTL or testbench files

## Technical Decisions
- Use standard Cadence filelist syntax: `+incdir+path/to/dir`
- Keep `XRUN_OPTS` for other flags (uvm, coverage, etc.)
- Modify both `sim` and `sim_gui` targets for consistency
