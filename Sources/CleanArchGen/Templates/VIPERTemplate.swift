import Foundation

enum VIPERTemplate {
    static func protocols(_ name: String) -> String {
        """
        import UIKit

        // MARK: - View
        protocol \(name)ViewProtocol: AnyObject {
            var presenter: \(name)PresenterProtocol? { get set }
            func showLoading()
            func hideLoading()
            func show(items: [\(name)Entity])
            func showError(_ message: String)
        }

        // MARK: - Presenter
        protocol \(name)PresenterProtocol: AnyObject {
            var view: \(name)ViewProtocol? { get set }
            var interactor: \(name)InteractorInputProtocol? { get set }
            var router: \(name)RouterProtocol? { get set }
            func viewDidLoad()
        }

        // MARK: - Interactor
        protocol \(name)InteractorInputProtocol: AnyObject {
            var presenter: \(name)InteractorOutputProtocol? { get set }
            func fetchItems()
        }

        protocol \(name)InteractorOutputProtocol: AnyObject {
            func didFetch(items: [\(name)Entity])
            func didFailFetching(error: Error)
        }

        // MARK: - Router
        protocol \(name)RouterProtocol: AnyObject {
            static func createModule() -> UIViewController
        }
        """
    }

    static func view(_ name: String) -> String {
        """
        import UIKit

        final class \(name)ViewController: UIViewController, \(name)ViewProtocol {
            var presenter: \(name)PresenterProtocol?

            override func viewDidLoad() {
                super.viewDidLoad()
                presenter?.viewDidLoad()
            }

            func showLoading() {
                // Show loading indicator
            }

            func hideLoading() {
                // Hide loading indicator
            }

            func show(items: [\(name)Entity]) {
                // Update UI with items
            }

            func showError(_ message: String) {
                // Show error alert
            }
        }
        """
    }

    static func interactor(_ name: String) -> String {
        """
        import Foundation

        final class \(name)Interactor: \(name)InteractorInputProtocol {
            weak var presenter: \(name)InteractorOutputProtocol?

            func fetchItems() {
                // TODO: Implement data fetching
                let items: [\(name)Entity] = []
                presenter?.didFetch(items: items)
            }
        }
        """
    }

    static func presenter(_ name: String) -> String {
        """
        import Foundation

        final class \(name)Presenter: \(name)PresenterProtocol {
            weak var view: \(name)ViewProtocol?
            var interactor: \(name)InteractorInputProtocol?
            var router: \(name)RouterProtocol?

            func viewDidLoad() {
                view?.showLoading()
                interactor?.fetchItems()
            }
        }

        extension \(name)Presenter: \(name)InteractorOutputProtocol {
            func didFetch(items: [\(name)Entity]) {
                view?.hideLoading()
                view?.show(items: items)
            }

            func didFailFetching(error: Error) {
                view?.hideLoading()
                view?.showError(error.localizedDescription)
            }
        }
        """
    }

    static func entity(_ name: String) -> String {
        """
        import Foundation

        struct \(name)Entity: Identifiable, Equatable {
            let id: String
            // Add your entity properties here
        }
        """
    }

    static func router(_ name: String) -> String {
        """
        import UIKit

        final class \(name)Router: \(name)RouterProtocol {
            static func createModule() -> UIViewController {
                let view = \(name)ViewController()
                let presenter = \(name)Presenter()
                let interactor = \(name)Interactor()
                let router = \(name)Router()

                view.presenter = presenter
                presenter.view = view
                presenter.interactor = interactor
                presenter.router = router
                interactor.presenter = presenter

                return view
            }
        }
        """
    }

    static func presenterTests(_ name: String) -> String {
        """
        import XCTest
        @testable import YourApp

        final class \(name)PresenterTests: XCTestCase {
            // TODO: Add presenter tests with mock view and interactor
        }
        """
    }
}
