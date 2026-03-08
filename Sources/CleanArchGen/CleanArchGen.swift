import ArgumentParser
import Foundation

@main
struct CleanArchGen: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "cleanarchgen",
        abstract: "Scaffold Clean Architecture modules for iOS projects.",
        version: "1.0.0",
        subcommands: [Generate.self],
        defaultSubcommand: Generate.self
    )
}

struct Generate: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Generate a new module with Clean Architecture structure."
    )

    @Argument(help: "Name of the module to generate (e.g., OrderList, UserProfile).")
    var moduleName: String

    @Option(name: .long, help: "Output directory path.")
    var outputPath: String = "."

    @Option(name: .long, help: "Architecture template: mvvm or viper.")
    var template: String = "mvvm"

    @Flag(name: .long, help: "Generate unit test files.")
    var withTests: Bool = false

    @Flag(name: .long, help: "Generate a Coordinator for navigation.")
    var withCoordinator: Bool = false

    @Flag(name: .long, help: "Generate DI container extension.")
    var withDi: Bool = false

    func run() throws {
        let generator = Generator(
            moduleName: moduleName,
            outputPath: outputPath,
            template: template == "viper" ? .viper : .mvvm,
            includeTests: withTests,
            includeCoordinator: withCoordinator,
            includeDI: withDi
        )
        try generator.generate()
    }
}
