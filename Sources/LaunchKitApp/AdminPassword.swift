// How the app runs its CLI as root for the system domain.
//
// The `with administrator privileges` of osascript asked for the password on every Start, Stop or
// Sync. Here the app asks for it itself, on the first such action, keeps it only in memory until the
// app quits, and hands it to `sudo -S` on stdin: never in the arguments, on disk or in the config.
//
// Touch ID is optional (offered once, switched in Settings). The password is then also saved in the
// login Keychain, and a fingerprint stands for typing it after the app is started again. It is the
// app which demands the fingerprint: the Keychain item itself is not bound to biometrics, that
// needs a Developer ID signature.
//
// 1. take the remembered password, else the saved one after Touch ID, else ask for it
// 2. check it with `sudo -v`; refused: forget it and ask again
// 3. run the command with sudo
//
// `-k` makes sudo ignore (and not create) its own cached credentials, so only this app benefits
// from the password which was typed.

import AppKit
import LaunchKitCore
import LocalAuthentication
import Security

final class AdminPassword: @unchecked Sendable {
    static let shared = AdminPassword()
    /// UserDefaults key. Absent: never asked whether to use Touch ID.
    static let touchIDKey = "touchID"

    static var touchIDAvailable: Bool {
        LAContext().canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
    }

    /// Switching off also removes the saved password. Switching on saves it at its next use.
    static func setTouchID(_ on: Bool) {
        UserDefaults.standard.set(on, forKey: touchIDKey)
        if !on { SecItemDelete(keychainItem as CFDictionary) }
    }

    /// Forgets the answer to the one-time offer (and the saved password): it is offered again after
    /// the next accepted password.
    static func resetTouchIDOffer() {
        setTouchID(false)
        UserDefaults.standard.removeObject(forKey: touchIDKey)
    }

    private static var keychainItem: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: "launchkit.admin-password",
         kSecAttrAccount as String: NSUserName()]
    }

    private let lock = NSLock()
    private var password: String?

    /// Blocks while the dialog is open: never call it on the main thread.
    func sudo(_ command: [String]) throws -> CmdResult {
        lock.lock()
        defer { lock.unlock() }
        var refusal: String?
        while true {
            guard let candidate = password ?? (refusal == nil ? Self.unlock() : nil) ?? Self.ask(refusal) else {
                throw SyncError(message: "cancelled: no administrator password")
            }
            let check = Self.run(["-v"], password: candidate)
            if check.ok {
                password = candidate
                Self.remember(candidate)
                return Self.run(["--"] + command, password: candidate)
            }
            password = nil
            SecItemDelete(Self.keychainItem as CFDictionary)
            refusal = check.message
        }
    }

    /// The saved password, after a fingerprint. nil: not used, not saved or cancelled.
    private static func unlock() -> String? {
        guard UserDefaults.standard.bool(forKey: touchIDKey), touchIDAvailable else { return nil }
        var query = keychainItem
        guard SecItemCopyMatching(query as CFDictionary, nil) == errSecSuccess else { return nil }
        let done = DispatchSemaphore(value: 0)
        let passed = Passed()
        let context = LAContext()
        context.localizedFallbackTitle = "Type password"
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                               localizedReason: "change system launch daemons") { ok, _ in
            passed.value = ok
            done.signal()
        }
        done.wait()
        guard passed.value else { return nil }
        query[kSecReturnData as String] = true
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess, let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private final class Passed: @unchecked Sendable { var value = false }

    /// Called with a password which sudo accepted: offers Touch ID once, saves when it is on.
    private static func remember(_ password: String) {
        guard touchIDAvailable else { return }
        if UserDefaults.standard.object(forKey: touchIDKey) == nil { setTouchID(offerTouchID()) }
        guard UserDefaults.standard.bool(forKey: touchIDKey) else { return }
        SecItemDelete(keychainItem as CFDictionary)
        var item = keychainItem
        item[kSecValueData as String] = Data(password.utf8)
        SecItemAdd(item as CFDictionary, nil)
    }

    private static func offerTouchID() -> Bool {
        DispatchQueue.main.sync {
            MainActor.assumeIsolated {
                let alert = NSAlert()
                alert.messageText = "Unlock with Touch ID?"
                alert.informativeText = "The password is saved in your login Keychain, and your fingerprint stands for typing it. You can change this in Settings."
                alert.addButton(withTitle: "Use Touch ID")
                alert.addButton(withTitle: "Not now")
                return alert.runModal() == .alertFirstButtonReturn
            }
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
