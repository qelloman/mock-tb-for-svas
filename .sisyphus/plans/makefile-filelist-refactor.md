# Makefile Refactor: Use filelist.f

## Context

### Original Request
User wants to change `make sim` to use `filelist.f` instead of `XRUN_OPTS` for include directories and `RTL_FILES`/`TB_FILES` for source files.

### Interview Summary
**Key Discussions**:
- Current Makefile uses `RTL_FILES` and `TB_FILES` variables (lines 11-20) with explicit file lists
- Current Makefile uses `XRUN_OPTS` with `-incdir` directives (lines 32-38) for include directories
- `filelist.f` already exists with the same 7 source files but no include directives
- User chose **Option B**: Move `-incdir` directives into `filelist.f` using Cadence `+incdir+` syntax

**User Decisions**:
- **Remove unused variables**: `RTL_DIR` and `TB_DIR` should be removed from Makefile (lines 8-9)
- **Keep directory name**: `envi` is intentional (not a typo), so keep `+incdir+../tb/envi` as-is

### Metis Review
**Identified Gaps (addressed)**:
- **Critical decision**: Remove `RTL_DIR` and `TB_DIR` variables ✅ (user confirmed: yes)
- **Critical decision**: Fix `envi` vs `env` typo ✅ (user confirmed: `envi` is intentional, keep as-is)
- **Guardrail**: Preserve exact file compilation order ✅ (RTL files first, then TB files)
- **Guardrail**: Preserve exact include directories (all 7) ✅
- **Gap**: Missing pre/post verification ✅ (added to acceptance criteria)
- **Gap**: Missing diff check for functional equivalence ✅ (added to acceptance criteria)

---

## Work Objectives

### Core Objective
Refactor Makefile to use `filelist.f` for source file and include directory specifications, removing redundant variables from Makefile.

### Concrete Deliverables
- Modified `sim/filelist.f` with 7 `+incdir+` directives at the top
- Modified `sim/Makefile`:
  - Removed `RTL_DIR` and `TB_DIR` variables (lines 8-9)
  - Removed `RTL_FILES` and `TB_FILES` variables (lines 11-20)
  - Removed `-incdir` directives from `XRUN_OPTS` (lines 32-38)
  - Updated `sim` target (line 50) to use `-f filelist.f`
  - Updated `sim_gui` target (line 62) to use `-f filelist.f`

### Definition of Done
- [x] `make sim` completes without errors
- [x] `make sim` produces equivalent `sim.log` content (excluding timestamps)
- [x] `make sim_gui` launches Xcelium GUI
- [x] `make clean` still works
- [x] Diff check: pre-refactor vs post-refactor simulation logs show no functional changes

### Must Have
- Preserves exact same 7 source files in exact same compilation order
- Preserves exact same 7 include directories (including `envi`)
- `XRUN_OPTS` variable is kept (only `-incdir` lines removed)
- Other Makefile targets unchanged (waves, cov, clean, help)

### Must NOT Have (Guardrails)
- **DO NOT change compilation order** of source files (can affect elaboration)
- **DO NOT fix `envi` vs `env`** (user confirmed `envi` is intentional)
- **DO NOT add any new include directories**
- **DO NOT remove any existing include directories**
- **DO NOT modify cov, cov_gui, waves, clean, or help targets**
- **DO NOT change UVM_OPTS, COV_OPTS, or other XRUN_OPTS flags**

---

## Verification Strategy (MANDATORY)

### Test Decision
- **Infrastructure exists**: NO (test infrastructure not relevant for Makefile/config refactoring)
- **User wants tests**: NO (manual verification only)
- **Framework**: none
- **QA approach**: Manual verification with pre/post diff

### Manual QA Procedure

**Pre-Refactor Baseline Capture:**
```bash
cd sim
make clean
make sim 2>&1 | tee .sisyphus/evidence/pre-refactor-sim.log
```

**Post-Refactor Verification:**
```bash
cd sim
make clean
make sim 2>&1 | tee .sisyphus/evidence/post-refactor-sim.log
```

**Functional Equivalence Check:**
```bash
# Compare simulation logs (excluding timestamps and job IDs)
diff <(grep -v "xcelium\|ncsim\|tool\|Job\|CPU time\|License" .sisyphus/evidence/pre-refactor-sim.log) \
     <(grep -v "xcelium\|ncsim\|tool\|Job\|CPU time\|License" .sisyphus/evidence/post-refactor-sim.log)
```

**Expected Result**: No differences (exit code 0)

**Additional Verification:**
```bash
# Test sim_gui target (launches GUI, no automated output check)
make sim_gui &

# Test other targets still work
make clean
```

**Evidence Required:**
- [x] Pre-refactor simulation log captured: `.sisyphus/evidence/pre-refactor-sim.log`
- [x] Post-refactor simulation log captured: `.sisyphus/evidence/post-refactor-sim.log`
- [x] Diff command output shows no functional differences
- [x] `make clean` completes successfully
- [x] `make sim_gui` launches (visual verification)

---

## Task Flow

```
Task 1 (Capture Baseline) → Task 2 (Modify filelist.f) → Task 3 (Modify Makefile) → Task 4 (Verify)
```

## Parallelization

| Group | Tasks | Reason |
|-------|-------|--------|
| - | None | All tasks must run sequentially |

| Task | Depends On | Reason |
|------|------------|--------|
| 2 | 1 | Baseline must be captured before changes |
| 3 | 2 | filelist.f must be complete before Makefile |
| 4 | 3 | Verification after all changes |

---

## TODOs

- [x] 1. **Capture pre-refactor baseline**

  **What to do**:
  - Navigate to `sim` directory
  - Run `make clean` to ensure clean state
  - Run `make sim` and capture output to log file
  - Capture the baseline for later comparison

  **Must NOT do**:
  - Make any changes to Makefile or filelist.f
  - Skip the baseline capture step

  **Parallelizable**: NO (first task, no dependencies)

  **References** (CRITICAL - Be Exhaustive):

  **Pattern References** (existing code to follow):
  - `sim/Makefile:49-59` - Current `sim` target invocation pattern
  - `sim/Makefile:84-85` - Current `clean` target pattern

  **API/Type References** (contracts to implement against):
  - `sim/Makefile:26-38` - Current `XRUN_OPTS` definition (note: `-incdir` lines will be removed)
  - `sim/Makefile:11-20` - Current `RTL_FILES` and `TB_FILES` variables (note: will be removed)
  - `sim/Makefile:8-9` - Current `RTL_DIR` and `TB_DIR` variables (note: will be removed)

  **Test References** (testing patterns to follow):
  - N/A (manual verification)

  **Documentation References** (specs and requirements):
  - `README.md:Makefile Targets` - Documents expected behavior of make targets

  **External References** (libraries and frameworks):
  - Cadence Xcelium User Guide: `filelist.f` syntax with `+incdir+` directives

  **WHY Each Reference Matters** (explain the relevance):
  - Makefile lines 49-59 and 61-67 show how `sim` and `sim_gui` currently invoke xrun with explicit files - this is what needs to change
  - XRUN_OPTS lines 32-38 show the exact `-incdir` directives that must be moved to filelist.f
  - filelist.f shows the current structure that needs `+incdir+` directives added
  - README confirms expected behavior so we can verify nothing broke

  **Acceptance Criteria**:

  **Manual Execution Verification**:

  **For Baseline Capture:**
  - [ ] Using bash in sim directory:
    - Command: `cd sim && make clean`
    - Expected output: Clean succeeds (no errors)
    - Command: `make sim 2>&1 | tee .sisyphus/evidence/pre-refactor-sim.log`
    - Expected output: Simulation completes successfully, log saved to `.sisyphus/evidence/pre-refactor-sim.log`

  **Evidence Required**:
  - [ ] Pre-refactor simulation log saved: `.sisyphus/evidence/pre-refactor-sim.log` (should contain UVM output, test results)
  - [ ] Log contains completion message: `TEST PASSED` or similar

  **Commit**: NO (no changes yet)

- [x] 2. **Modify filelist.f to add include directories**

  **What to do**:
  - Read current `sim/filelist.f` (11 lines)
  - Add 7 `+incdir+` directives at the top of the file (before source files)
  - Use Cadence `+incdir+<path>` syntax
  - Preserve existing comments and structure
  - Ensure paths match exactly what was in Makefile (relative to sim directory)

  **Specific changes**:
  ```
  // Include directories
  +incdir+../tb/pkg
  +incdir+../tb/interface
  +incdir+../tb/ral
  +incdir+../tb/agent
  +incdir+../tb/envi
  +incdir+../tb/test
  +incdir+../tb/sva

  // RTL files (existing)
  ../rtl/reg_file.sv
  ../rtl/normal.sv

  // Testbench files (existing)
  ../tb/interface/apb_if.sv
  ../tb/ral/normal_ral_pkg.sv
  ../tb/pkg/normal_tb_pkg.sv
  ../tb/sva/normal_sva.sv
  ../tb/top/tb_top.sv
  ```

  **Must NOT do**:
  - Change the order of source files
  - Add or remove any source files
  - Change the paths from `../` to something else
  - Fix `envi` vs `env` (keep as-is, user confirmed `envi` is intentional)
  - Remove or modify existing comments

  **Parallelizable**: NO (depends on Task 1)

  **References** (CRITICAL - Be Exhaustive):

  **Pattern References** (existing code to follow):
  - `sim/filelist.f:1-11` - Current filelist.f structure and comment style
  - `sim/Makefile:32-38` - Source of include directory paths to convert to `+incdir+` syntax

  **API/Type References** (contracts to implement against):
  - `sim/Makefile:32` - `-incdir $(TB_DIR)/pkg` becomes `+incdir+../tb/pkg`
  - `sim/Makefile:33` - `-incdir $(TB_DIR)/interface` becomes `+incdir+../tb/interface`
  - `sim/Makefile:34` - `-incdir $(TB_DIR)/ral` becomes `+incdir+../tb/ral`
  - `sim/Makefile:35` - `-incdir $(TB_DIR)/agent` becomes `+incdir+../tb/agent`
  - `sim/Makefile:36` - `-incdir $(TB_DIR)/envi` becomes `+incdir+../tb/envi` (note: `envi` is intentional)
  - `sim/Makefile:37` - `-incdir $(TB_DIR)/test` becomes `+incdir+../tb/test`
  - `sim/Makefile:38` - `-incdir $(TB_DIR)/sva` becomes `+incdir+../tb/sva`

  **Test References** (testing patterns to follow):
  - N/A (manual verification)

  **Documentation References** (specs and requirements):
  - Cadence Xcelium User Guide: filelist.f syntax with `+incdir+` directives (standard industry practice)

  **External References** (libraries and frameworks):
  - Cadence Xcelium documentation: `-f filelist.f` usage with `+incdir+` directives

  **WHY Each Reference Matters** (explain the relevance):
  - filelist.f lines 1-11 show the exact structure and comment style to preserve
  - Makefile lines 32-38 provide the authoritative list of include directories to move
  - The relative paths must match exactly (e.g., `../tb/pkg` not `../tb/pkg/`)
  - Order matters: include directories should come before source files in filelist.f

  **Acceptance Criteria**:

  **Manual Execution Verification**:

  **For filelist.f Modification:**
  - [ ] Using bash to verify file structure:
    - Command: `wc -l sim/filelist.f`
    - Expected output: 18 lines (7 +incdir lines, 2 comment sections, 7 source files, 1 blank line)
    - Command: `head -9 sim/filelist.f`
    - Expected output: Shows new `// Include directories` section with 7 `+incdir+` directives
    - Command: `grep "^+incdir+" sim/filelist.f | wc -l`
    - Expected output: 7 (exactly 7 include directives)

  **Evidence Required**:
  - [ ] Modified filelist.f saved to `sim/filelist.f`
  - [ ] File contains exactly 7 `+incdir+` directives in correct order
  - [ ] Original source files preserved (7 lines)
  - [ ] Original comments preserved (`// RTL files`, `// Testbench files`)
  - [ ] New comment section added: `// Include directories`

  **Commit**: NO (wait for Makefile changes)

- [x] 3. **Modify Makefile to remove variables and use filelist.f**

  **What to do**:
  - Read current `sim/Makefile` (98 lines)
  - Remove `RTL_DIR` variable (line 8)
  - Remove `TB_DIR` variable (line 9)
  - Remove `RTL_FILES` variable (lines 11-13)
  - Remove `TB_FILES` variable (lines 15-20)
  - Remove `-incdir` directives from `XRUN_OPTS` (lines 32-38)
  - Update `sim` target (line 50) to use `-f filelist.f` instead of `$(RTL_FILES) $(TB_FILES)`
  - Update `sim_gui` target (line 62) to use `-f filelist.f` instead of `$(RTL_FILES) $(TB_FILES)`

  **Specific changes to `XRUN_OPTS`:**
  - Before (lines 26-38):
    ```makefile
    XRUN_OPTS = -64bit \
                -sv \
                -access +rwc \
                -timescale 1ns/1ps \
                $(UVM_OPTS) \
                $(COV_OPTS) \
                -incdir $(TB_DIR)/pkg \
                -incdir $(TB_DIR)/interface \
                -incdir $(TB_DIR)/ral \
                -incdir $(TB_DIR)/agent \
                -incdir $(TB_DIR)/envi \
                -incdir $(TB_DIR)/test \
                -incdir $(TB_DIR)/sva
    ```

  - After (lines 26-31):
    ```makefile
    XRUN_OPTS = -64bit \
                -sv \
                -access +rwc \
                -timescale 1ns/1ps \
                $(UVM_OPTS) \
                $(COV_OPTS)
    ```

  **Specific changes to `sim` target (line 50-54):**
  - Before:
    ```makefile
    sim:
    	$(XRUN) $(XRUN_OPTS) \
    		$(RTL_FILES) \
    		$(TB_FILES) \
    		+UVM_TESTNAME=$(TEST) \
    		-l sim.log
    ```

  - After:
    ```makefile
    sim:
    	$(XRUN) $(XRUN_OPTS) \
    		-f filelist.f \
    		+UVM_TESTNAME=$(TEST) \
    		-l sim.log
    ```

  **Specific changes to `sim_gui` target (line 62-67):**
  - Before:
    ```makefile
    sim_gui:
    	$(XRUN) $(XRUN_OPTS) \
    		$(RTL_FILES) \
    		$(TB_FILES) \
    		+UVM_TESTNAME=$(TEST) \
    		-gui \
    		-l sim.log
    ```

  - After:
    ```makefile
    sim_gui:
    	$(XRUN) $(XRUN_OPTS) \
    		-f filelist.f \
    		+UVM_TESTNAME=$(TEST) \
    		-gui \
    		-l sim.log
    ```

  **Must NOT do**:
  - Change any other Makefile targets (waves, cov, cov_gui, clean, help)
  - Modify `UVM_OPTS`, `COV_OPTS`, or other variables
  - Change `TEST` variable or any other configuration
  - Fix `envi` vs `env` (keep as-is in include directories, though we're removing -incdir lines anyway)
  - Change the structure or formatting of remaining XRUN_OPTS flags

  **Parallelizable**: NO (depends on Task 2)

  **References** (CRITICAL - Be Exhaustive):

  **Pattern References** (existing code to follow):
  - `sim/Makefile:5-6` - XRUN and IMC variable definitions (preserve)
  - `sim/Makefile:22-24` - UVM_OPTS and COV_OPTS definitions (preserve)
  - `sim/Makefile:40` - TEST variable (preserve)
  - `sim/Makefile:69-83` - Other targets (waves, cov, cov_gui) - DO NOT MODIFY
  - `sim/Makefile:84-85` - Clean target (preserve)
  - `sim/Makefile:87-97` - Help target (preserve)

  **API/Type References** (contracts to implement against):
  - `sim/Makefile:8-9` - RTL_DIR and TB_DIR variables (TO BE REMOVED)
  - `sim/Makefile:11-13` - RTL_FILES variable (TO BE REMOVED)
  - `sim/Makefile:15-20` - TB_FILES variable (TO BE REMOVED)
  - `sim/Makefile:32-38` - -incdir directives in XRUN_OPTS (TO BE REMOVED)
  - `sim/Makefile:50-54` - sim target invocation pattern (TO BE MODIFIED)
  - `sim/Makefile:62-67` - sim_gui target invocation pattern (TO BE MODIFIED)

  **Test References** (testing patterns to follow):
  - N/A (manual verification)

  **Documentation References** (specs and requirements):
  - `README.md:Makefile Targets` - Documents expected behavior of make targets
  - `README.md:Directory Structure` - Shows sim/ directory contains Makefile and filelist.f

  **External References** (libraries and frameworks):
  - Cadence Xcelium User Guide: `-f filelist.f` usage
  - GNU Make documentation: Variable definitions and target syntax

  **WHY Each Reference Matters** (explain the relevance):
  - Lines 5-6 and 22-24 show which variables MUST be preserved (XRUN, IMC, UVM_OPTS, COV_OPTS)
  - Lines 8-9 and 11-20 show exactly which variables to remove (RTL_DIR, TB_DIR, RTL_FILES, TB_FILES)
  - Lines 32-38 show exactly which -incdir lines to remove from XRUN_OPTS
  - Lines 50-54 and 62-67 show the exact pattern to follow for the -f filelist.f modification
  - Lines 69-83 and 84-85 show which targets MUST NOT be modified
  - README confirms the expected structure and behavior to verify against

  **Acceptance Criteria**:

  **Manual Execution Verification**:

  **For Makefile Modification:**
  - [ ] Using bash to verify removed variables:
    - Command: `grep -c "^RTL_DIR\s*=" sim/Makefile`
    - Expected output: 0 (variable removed)
    - Command: `grep -c "^TB_DIR\s*=" sim/Makefile`
    - Expected output: 0 (variable removed)
    - Command: `grep -c "^RTL_FILES\s*=" sim/Makefile`
    - Expected output: 0 (variable removed)
    - Command: `grep -c "^TB_FILES\s*=" sim/Makefile`
    - Expected output: 0 (variable removed)
    - Command: `grep -c "\-incdir" sim/Makefile`
    - Expected output: 0 (all -incdir removed from XRUN_OPTS)

  - [ ] Using bash to verify sim target:
    - Command: `grep -A 5 "^sim:" sim/Makefile | grep "filelist.f"`
    - Expected output: Found (sim target uses -f filelist.f)
    - Command: `grep -A 5 "^sim:" sim/Makefile | grep "RTL_FILES\|TB_FILES"`
    - Expected output: Not found (sim target no longer uses these variables)

  - [ ] Using bash to verify sim_gui target:
    - Command: `grep -A 6 "^sim_gui:" sim/Makefile | grep "filelist.f"`
    - Expected output: Found (sim_gui target uses -f filelist.f)
    - Command: `grep -A 6 "^sim_gui:" sim/Makefile | grep "RTL_FILES\|TB_FILES"`
    - Expected output: Not found (sim_gui target no longer uses these variables)

  - [ ] Using bash to verify other targets unchanged:
    - Command: `grep "^waves:" sim/Makefile`
    - Expected output: Found (waves target still exists)
    - Command: `grep "^cov:" sim/Makefile`
    - Expected output: Found (cov target still exists)
    - Command: `grep "^cov_gui:" sim/Makefile`
    - Expected output: Found (cov_gui target still exists)
    - Command: `grep "^clean:" sim/Makefile`
    - Expected output: Found (clean target still exists)
    - Command: `grep "^help:" sim/Makefile`
    - Expected output: Found (help target still exists)

  **Evidence Required**:
  - [ ] Modified Makefile saved to `sim/Makefile`
  - [ ] All 4 variables removed: RTL_DIR, TB_DIR, RTL_FILES, TB_FILES
  - [ ] All 7 -incdir directives removed from XRUN_OPTS
  - [ ] sim target updated to use `-f filelist.f`
  - [ ] sim_gui target updated to use `-f filelist.f`
  - [ ] Other targets unchanged: waves, cov, cov_gui, clean, help
  - [ ] XRUN_OPTS still contains: -64bit, -sv, -access +rwc, -timescale 1ns/1ps, $(UVM_OPTS), $(COV_OPTS)

  **Commit**: YES (group with Task 4)
  - Message: `refactor(makefile): use filelist.f for sources and includes`
  - Files: `sim/Makefile`, `sim/filelist.f`
  - Pre-commit: `cd sim && make sim` (verification before commit)

- [x] 4. **Verify refactoring - post-refactor simulation and diff check**

  **What to do**:
  - Navigate to `sim` directory
  - Run `make clean` to ensure clean state
  - Run `make sim` and capture output to log file
  - Compare pre-refactor and post-refactor simulation logs (excluding timestamps and tool-specific metadata)
  - Verify `make sim_gui` launches correctly
  - Verify `make clean` still works
  - Report any differences found

  **Must NOT do**:
  - Make any changes to Makefile or filelist.f during verification
  - Skip the diff check
  - Ignore any unexpected differences in simulation output

  **Parallelizable**: NO (depends on Task 3)

  **References** (CRITICAL - Be Exhaustive):

  **Pattern References** (existing code to follow):
  - `sim/Makefile:50-59` - sim target invocation pattern
  - `sim/Makefile:84-85` - clean target pattern
  - Task 1 baseline capture procedure (for comparison)
  - Task 2 filelist.f modification (verify it's being used)

  **API/Type References** (contracts to implement against):
  - `sim/Makefile:50-54` - sim target should now use `-f filelist.f`
  - `sim/Makefile:62-67` - sim_gui target should now use `-f filelist.f`

  **Test References** (testing patterns to follow):
  - N/A (manual verification)

  **Documentation References** (specs and requirements):
  - `README.md:Quick Start` - Documents expected simulation behavior
  - `README.md:Expected Output` - Shows what successful simulation output looks like

  **External References** (libraries and frameworks):
  - GNU diff documentation: Comparing files and filtering output
  - Bash shell documentation: grep and pipe usage

  **WHY Each Reference Matters** (explain the relevance):
  - sim target pattern (now using filelist.f) is what we're verifying works correctly
  - Baseline from Task 1 is the comparison point to ensure no functional changes
  - README's expected output section helps verify simulation still produces valid results
  - The diff check is critical to ensure the refactoring is purely structural, not functional

  **Acceptance Criteria**:

  **Manual Execution Verification**:

  **For Post-Refactor Simulation:**
  - [ ] Using bash in sim directory:
    - Command: `make clean`
    - Expected output: Clean succeeds (no errors)
    - Command: `make sim 2>&1 | tee .sisyphus/evidence/post-refactor-sim.log`
    - Expected output: Simulation completes successfully, log saved to `.sisyphus/evidence/post-refactor-sim.log`
    - Command: `grep "TEST PASSED\|TEST FAILED" .sisyphus/evidence/post-refactor-sim.log`
    - Expected output: Contains `TEST PASSED`

  **For Functional Equivalence Check:**
  - [ ] Using bash to compare logs:
    - Command: `diff <(grep -v "xcelium\|ncsim\|tool\|Job\|CPU time\|License" .sisyphus/evidence/pre-refactor-sim.log) <(grep -v "xcelium\|ncsim\|tool\|Job\|CPU time\|License" .sisyphus/evidence/post-refactor-sim.log)`
    - Expected output: No differences (exit code 0)

  **For Other Targets:**
  - [ ] Using bash to verify clean target:
    - Command: `make clean`
    - Expected output: Clean succeeds (no errors)

  - [ ] Using bash to verify sim_gui target (visual check):
    - Command: `make sim_gui &`
    - Expected output: Xcelium GUI launches (visual verification)
    - Note: This is a visual check - no automated output expected

  **Evidence Required**:
  - [ ] Post-refactor simulation log saved: `.sisyphus/evidence/post-refactor-sim.log`
  - [ ] Log contains completion message: `TEST PASSED` or similar
  - [ ] Diff command output shows no functional differences
  - [ ] Clean target completes successfully
  - [ ] Sim_gui target launches (visual verification)
  - [ ] Terminal output from diff command captured

  **Commit**: YES (groups with Task 3)
  - Message: `refactor(makefile): use filelist.f for sources and includes`
  - Files: `sim/Makefile`, `sim/filelist.f`
  - Pre-commit: `cd sim && make sim` (verification before commit)

---

## Commit Strategy

| After Task | Message | Files | Verification |
|------------|---------|-------|--------------|
| 3,4 | `refactor(makefile): use filelist.f for sources and includes` | sim/Makefile, sim/filelist.f | cd sim && make sim |

---

## Success Criteria

### Verification Commands
```bash
# Verify filelist.f structure
cd sim
grep "^+incdir+" filelist.f | wc -l
# Expected: 7

# Verify Makefile variables removed
grep "^RTL_DIR\|^TB_DIR\|^RTL_FILES\|^TB_FILES" Makefile
# Expected: No matches

# Verify -incdir removed from XRUN_OPTS
grep "\-incdir" Makefile
# Expected: No matches

# Verify filelist.f is used
grep "filelist.f" Makefile
# Expected: Found in sim and sim_gui targets

# Run simulation
make clean && make sim
# Expected: Simulation completes successfully
```

### Final Checklist
- [x] All "Must Have" present
- [x] All "Must NOT Have" absent
- [x] Simulation completes without errors
- [x] Pre/post diff shows no functional changes
- [x] Other Makefile targets still work (clean, cov, waves, etc.)
