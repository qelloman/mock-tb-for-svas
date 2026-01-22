# coverage.tcl - IMC script for assertion coverage report

# Load the database
# (already loaded via -load option)

# Report assertion coverage
puts "=============================================="
puts "Assertion Coverage Report"
puts "=============================================="
report -summary -metrics assertion -cumulative on -assertionStatus

# Report functional coverage if any
puts ""
puts "=============================================="
puts "Functional Coverage Report"
puts "=============================================="
report -summary -metrics covergroup

# Exit
exit
