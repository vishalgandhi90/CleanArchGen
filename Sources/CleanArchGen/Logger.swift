import Foundation

enum Logger {
    static func success(_ message: String) {
        print("  \u{001B}[32m✓\u{001B}[0m \(message)")
    }

    static func error(_ message: String) {
        print("  \u{001B}[31m✗\u{001B}[0m \(message)")
    }

    static func info(_ message: String) {
        print("  \u{001B}[34mℹ\u{001B}[0m \(message)")
    }
}
