import Foundation

enum MVVMTemplate {
    static func viewModel(_ name: String) -> String {
        """
        import Foundation
        import Combine

        @MainActor
        final class \(name)ViewModel: ObservableObject {
            @Published var items: [\(name)Model] = []
            @Published var isLoading = false
            @Published var errorMessage: String?

            private let useCase: \(name)UseCase

            init(useCase: \(name)UseCase) {
                self.useCase = useCase
            }

            func load() async {
                isLoading = true
                errorMessage = nil
                do {
                    items = try await useCase.execute()
                } catch {
                    errorMessage = error.localizedDescription
                }
                isLoading = false
            }
        }
        """
    }

    static func view(_ name: String) -> String {
        """
        import SwiftUI

        struct \(name)View: View {
            @StateObject private var viewModel: \(name)ViewModel

            init(viewModel: \(name)ViewModel) {
                _viewModel = StateObject(wrappedValue: viewModel)
            }

            var body: some View {
                Group {
                    if viewModel.isLoading {
                        ProgressView()
                    } else if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                    } else {
                        List(viewModel.items, id: \\.id) { item in
                            Text(item.id)
                        }
                    }
                }
                .task {
                    await viewModel.load()
                }
            }
        }
        """
    }

    static func useCase(_ name: String) -> String {
        """
        import Foundation

        protocol \(name)UseCase {
            func execute() async throws -> [\(name)Model]
        }

        final class \(name)UseCaseImpl: \(name)UseCase {
            private let repository: \(name)Repository

            init(repository: \(name)Repository) {
                self.repository = repository
            }

            func execute() async throws -> [\(name)Model] {
                try await repository.fetchAll()
            }
        }
        """
    }

    static func model(_ name: String) -> String {
        """
        import Foundation

        struct \(name)Model: Identifiable, Equatable {
            let id: String
            // Add your model properties here
        }
        """
    }

    static func repositoryProtocol(_ name: String) -> String {
        """
        import Foundation

        protocol \(name)Repository {
            func fetchAll() async throws -> [\(name)Model]
            func fetchById(_ id: String) async throws -> \(name)Model
        }
        """
    }

    static func repositoryImpl(_ name: String) -> String {
        """
        import Foundation

        final class \(name)RepositoryImpl: \(name)Repository {
            private let remoteDataSource: \(name)RemoteDataSource

            init(remoteDataSource: \(name)RemoteDataSource) {
                self.remoteDataSource = remoteDataSource
            }

            func fetchAll() async throws -> [\(name)Model] {
                try await remoteDataSource.fetchAll()
            }

            func fetchById(_ id: String) async throws -> \(name)Model {
                try await remoteDataSource.fetchById(id)
            }
        }
        """
    }

    static func dataSource(_ name: String) -> String {
        """
        import Foundation

        protocol \(name)RemoteDataSource {
            func fetchAll() async throws -> [\(name)Model]
            func fetchById(_ id: String) async throws -> \(name)Model
        }

        final class \(name)RemoteDataSourceImpl: \(name)RemoteDataSource {
            func fetchAll() async throws -> [\(name)Model] {
                // TODO: Implement API call
                fatalError("Not implemented")
            }

            func fetchById(_ id: String) async throws -> \(name)Model {
                // TODO: Implement API call
                fatalError("Not implemented")
            }
        }
        """
    }

    static func coordinator(_ name: String) -> String {
        """
        import UIKit

        protocol \(name)CoordinatorDelegate: AnyObject {
            func didFinish\(name)()
        }

        final class \(name)Coordinator {
            weak var delegate: \(name)CoordinatorDelegate?
            private let navigationController: UINavigationController

            init(navigationController: UINavigationController) {
                self.navigationController = navigationController
            }

            func start() {
                // Create dependencies and present the view
            }
        }
        """
    }

    static func diContainer(_ name: String) -> String {
        """
        import Foundation

        // Register \(name) module dependencies in your DI container
        extension DependencyContainer {
            func register\(name)Module() {
                register(\(name)RemoteDataSource.self) {
                    \(name)RemoteDataSourceImpl()
                }
                register(\(name)Repository.self) {
                    \(name)RepositoryImpl(remoteDataSource: self.resolve())
                }
                register(\(name)UseCase.self) {
                    \(name)UseCaseImpl(repository: self.resolve())
                }
                register(\(name)ViewModel.self) {
                    \(name)ViewModel(useCase: self.resolve())
                }
            }
        }
        """
    }

    static func viewModelTests(_ name: String) -> String {
        """
        import XCTest
        @testable import YourApp

        @MainActor
        final class \(name)ViewModelTests: XCTestCase {
            private var viewModel: \(name)ViewModel!
            private var mockUseCase: Mock\(name)UseCase!

            override func setUp() {
                super.setUp()
                mockUseCase = Mock\(name)UseCase()
                viewModel = \(name)ViewModel(useCase: mockUseCase)
            }

            func testLoadSuccess() async {
                let expected = [\(name)Model(id: "1")]
                mockUseCase.stubbedResult = expected

                await viewModel.load()

                XCTAssertEqual(viewModel.items, expected)
                XCTAssertFalse(viewModel.isLoading)
                XCTAssertNil(viewModel.errorMessage)
            }

            func testLoadFailure() async {
                mockUseCase.shouldThrow = true

                await viewModel.load()

                XCTAssertTrue(viewModel.items.isEmpty)
                XCTAssertNotNil(viewModel.errorMessage)
            }
        }
        """
    }

    static func mockUseCase(_ name: String) -> String {
        """
        import Foundation
        @testable import YourApp

        final class Mock\(name)UseCase: \(name)UseCase {
            var stubbedResult: [\(name)Model] = []
            var shouldThrow = false

            func execute() async throws -> [\(name)Model] {
                if shouldThrow {
                    throw NSError(domain: "Test", code: -1)
                }
                return stubbedResult
            }
        }
        """
    }
}
