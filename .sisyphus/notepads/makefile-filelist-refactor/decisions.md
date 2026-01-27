# Architectural Decisions - Makefile Filelist Refactor

## Key Decisions
- **Remove unused variables**: RTL_DIR and TB_DIR removed (user confirmed)
- **Keep directory name**: `envi` is intentional, not a typo (user confirmed)
- **Option B chosen**: Move `-incdir` directives into filelist.f using `+incdir+` syntax

