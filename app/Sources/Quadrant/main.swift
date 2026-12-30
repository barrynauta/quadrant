import Foundation
import QuadrantAppKit

// Test seams (decision E1): only a test build, compiled with QUADRANT_TEST_SEAMS (`stack.sh up`), reads the
// QUADRANT_* variables. Any other build drops them before anything reads the environment, so none of them can
// steer the app: run a program, answer a file panel or write to a path (design review 70c of run 2b, OWT-A02).
#if !QUADRANT_TEST_SEAMS
for key in ProcessInfo.processInfo.environment.keys where key.hasPrefix("QUADRANT_") { unsetenv(key) }
#endif

QuadrantMain.run()
