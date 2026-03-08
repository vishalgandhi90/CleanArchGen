import Foundation

enum ArchTemplate {
    case mvvm
    case viper
}

struct Generator {
    let moduleName: String
    let outputPath: String
    let template: ArchTemplate
    let includeTests: Bool
    let includeCoordinator: Bool
    let includeDI: Bool

    func generate() throws {
        Logger.info("Generating \(template == .mvvm ? "MVVM" : "VIPER") module: \(moduleName)")

        let files: [(path: String, content: String)]

        switch template {
        case .mvvm:
            files = generateMVVM()
        case .viper:
            files = generateVIPER()
        }

        for file in files {
            let fullPath = (outputPath as NSString).appendingPathComponent(file.path)
            try FileWriter.write(content: file.content, to: fullPath)
            Logger.success("Created \(file.path)")
        }

        Logger.info("Module \(moduleName) generated successfully!")
    }

    private func generateMVVM() -> [(path: String, content: String)] {
        var files: [(String, String)] = []
        let base = "\(moduleName)"

        // Presentation
        files.append(("\(base)/Presentation/\(moduleName)ViewModel.swift", MVVMTemplate.viewModel(moduleName)))
        files.append(("\(base)/Presentation/\(moduleName)View.swift", MVVMTemplate.view(moduleName)))

        // Domain
        files.append(("\(base)/Domain/UseCases/\(moduleName)UseCase.swift", MVVMTemplate.useCase(moduleName)))
        files.append(("\(base)/Domain/Models/\(moduleName)Model.swift", MVVMTemplate.model(moduleName)))
        files.append(("\(base)/Domain/Repositories/\(moduleName)Repository.swift", MVVMTemplate.repositoryProtocol(moduleName)))

        // Data
        files.append(("\(base)/Data/Repositories/\(moduleName)RepositoryImpl.swift", MVVMTemplate.repositoryImpl(moduleName)))
        files.append(("\(base)/Data/DataSources/\(moduleName)RemoteDataSource.swift", MVVMTemplate.dataSource(moduleName)))

        if includeCoordinator {
            files.append(("\(base)/Presentation/\(moduleName)Coordinator.swift", MVVMTemplate.coordinator(moduleName)))
        }

        if includeDI {
            files.append(("\(base)/DI/\(moduleName)Assembly.swift", MVVMTemplate.diContainer(moduleName)))
        }

        if includeTests {
            files.append(("\(base)/Tests/\(moduleName)ViewModelTests.swift", MVVMTemplate.viewModelTests(moduleName)))
            files.append(("\(base)/Tests/Mock\(moduleName)UseCase.swift", MVVMTemplate.mockUseCase(moduleName)))
        }

        return files
    }

    private func generateVIPER() -> [(path: String, content: String)] {
        var files: [(String, String)] = []
        let base = "\(moduleName)"

        files.append(("\(base)/\(moduleName)View.swift", VIPERTemplate.view(moduleName)))
        files.append(("\(base)/\(moduleName)Interactor.swift", VIPERTemplate.interactor(moduleName)))
        files.append(("\(base)/\(moduleName)Presenter.swift", VIPERTemplate.presenter(moduleName)))
        files.append(("\(base)/\(moduleName)Entity.swift", VIPERTemplate.entity(moduleName)))
        files.append(("\(base)/\(moduleName)Router.swift", VIPERTemplate.router(moduleName)))
        files.append(("\(base)/\(moduleName)Protocols.swift", VIPERTemplate.protocols(moduleName)))

        if includeTests {
            files.append(("\(base)/Tests/\(moduleName)PresenterTests.swift", VIPERTemplate.presenterTests(moduleName)))
        }

        return files
    }
}
