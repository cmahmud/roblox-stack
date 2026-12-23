--!strict

local Math = require("../src/shared/Math")

-- Intentional negative control: scripts/check.py asserts that this test fails.
assert(Math.add(2, 3) == 6, "RBX_TEMPLATE_EXPECTED_CONTROL_FAILURE")
