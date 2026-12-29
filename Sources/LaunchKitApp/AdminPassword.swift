// How the app runs its CLI as root for the system domain.
//
// The `with administrator privileges` of osascript asked for the password on every Start, Stop or
// Sync. Here the app asks for it itself, on the first such action, keeps it only in memory until the
// app quits, and hands it to `sudo -S` on stdin: never in the arguments, on disk or in the config.
//
// 1. take the remembered password, else ask for it
// 2. check it with `sudo -v`; refused: forget it and ask again
// 3. run the command with sudo
//
// `-k` makes sudo ignore (and not create) its own cached credentials, so only this app benefits
// from the password which was typed.

import AppKit
import LaunchKitCore

final class AdminPassword: @unchecked Sendable {
    static let shared = AdminPassword()
    private let lock = NSLock()
    private var password: String?

    /// Blocks while the dialog is open: never call it on the main thread.
    func sudo(_ command: [String]) throws -> CmdResult {
        lock.lock()
        defer { lock.unlock() }
        var refusal: String?
        while true {
            guard let candidate = password ?? Self.ask(refusal) else {
                throw SyncError(message: "cancelled: no administrator password")
            }
            let check = Self.run(["-v"], password: candidate)
            if check.ok {
                password = candidate
                return Self.run(["--"] + command, password: candidate)
            }
            password = nil
            refusal = check.message
        }
    }

    private static func ask(_ refusal: String?) -> String? {
        DispatchQueue.main.sync {
            MainActor.assumeIsolated {
                let alert = NSAlert()
                alert.messageText = "LaunchKit wants to change system launch daemons."
                var text = "Enter the password of \(NSUserName()). It is kept in memory until you quit LaunchKit."
                if let refusal { text = "\(refusal)\n\n\(text)" }
                alert.informativeText = text
                let field = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
                alert.accessoryView = field
                alert.addButton(withTitle: "OK")
                alert.addButton(withTitle: "Cancel")
                alert.window.initialFirstResponder = field
                return alert.runModal() == .alertFirstButtonReturn ? field.stringValue : nil
            }
        }
    }

    private static func run(_ args: [String], password: String) -> CmdResult {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/sudo")
        p.arguments = ["-S", "-k", "-p", ""] + args
        let input = Pipe(), output = Pipe()
        p.standardInput = input
        p.standardOutput = output
        p.standardError = output
        do {
            // Written before the start: it fits in the pipe buffer, and cannot hit a closed pipe.
            try input.fileHandleForWriting.write(contentsOf: Data("\(password)\n".utf8))
            try input.fileHandleForWriting.close()
            try p.run()
        } catch {
            return CmdResult(status: 127, err: "sudo: \(error.localizedDescription)")
        }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return CmdResult(status: p.terminationStatus, err: String(decoding: data, as: UTF8.self))
    }
}
