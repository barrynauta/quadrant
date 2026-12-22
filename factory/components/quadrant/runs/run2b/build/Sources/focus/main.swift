import Foundation
import FocusCLIKit

// `focus`: the command line of Quadrant (COMMANDS.md). All logic lives in FocusCLIKit.
var env = RunEnvironment(environment: ProcessInfo.processInfo.environment,
                         stdoutIsTerminal: isatty(STDOUT_FILENO) == 1,
                         stdinIsTerminal: isatty(STDIN_FILENO) == 1,
                         readStdin: { String(decoding: FileHandle.standardInput.readDataToEndOfFile(), as: UTF8.self) })
let result = FocusCLI.run(Array(CommandLine.arguments.dropFirst()), env)
FileHandle.standardOutput.write(Data(result.stdout.utf8))
FileHandle.standardError.write(Data(result.stderr.utf8))
exit(result.exitCode)
