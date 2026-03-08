# CleanArchGen

![CI](https://github.com/vishalgandhi90/CleanArchGen/actions/workflows/ci.yml/badge.svg)
![Swift 5.9+](https://img.shields.io/badge/Swift-5.9+-orange.svg)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)

A CLI tool that scaffolds Clean Architecture modules for iOS projects. Generate MVVM or VIPER modules with a single command — complete with ViewModels, UseCases, Repositories, and tests.

## Installation

### Build from Source

```bash
git clone https://github.com/vishalgandhi90/CleanArchGen.git
cd CleanArchGen
swift build -c release
cp .build/release/cleanarchgen /usr/local/bin/
```

## Usage

### Generate an MVVM Module

```bash
cleanarchgen generate OrderList
```

### Generate with All Options

```bash
cleanarchgen generate UserProfile \
  --output-path ./Features \
  --template mvvm \
  --with-tests \
  --with-coordinator \
  --with-di
```

### Generate a VIPER Module

```bash
cleanarchgen generate ProductDetail --template viper --with-tests
```

## Generated Structure

### MVVM (default)

```
OrderList/
├── Presentation/
│   ├── OrderListViewModel.swift
│   ├── OrderListView.swift
│   └── OrderListCoordinator.swift        (--with-coordinator)
├── Domain/
│   ├── UseCases/
│   │   └── OrderListUseCase.swift
│   ├── Models/
│   │   └── OrderListModel.swift
│   └── Repositories/
│       └── OrderListRepository.swift      (protocol)
├── Data/
│   ├── Repositories/
│   │   └── OrderListRepositoryImpl.swift
│   └── DataSources/
│       └── OrderListRemoteDataSource.swift
├── DI/
│   └── OrderListAssembly.swift            (--with-di)
└── Tests/
    ├── OrderListViewModelTests.swift      (--with-tests)
    └── MockOrderListUseCase.swift         (--with-tests)
```

### VIPER

```
ProductDetail/
├── ProductDetailProtocols.swift
├── ProductDetailView.swift
├── ProductDetailInteractor.swift
├── ProductDetailPresenter.swift
├── ProductDetailEntity.swift
├── ProductDetailRouter.swift
└── Tests/
    └── ProductDetailPresenterTests.swift  (--with-tests)
```

## Generated Code Example

The generated ViewModel uses modern Swift patterns:

```swift
@MainActor
final class OrderListViewModel: ObservableObject {
    @Published var items: [OrderListModel] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let useCase: OrderListUseCase

    init(useCase: OrderListUseCase) {
        self.useCase = useCase
    }

    func load() async {
        isLoading = true
        do {
            items = try await useCase.execute()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
```

## Options

| Option | Description | Default |
|--------|-------------|---------|
| `--output-path` | Directory to generate files in | Current directory |
| `--template` | Architecture template (`mvvm` or `viper`) | `mvvm` |
| `--with-tests` | Generate unit test files | `false` |
| `--with-coordinator` | Generate Coordinator (MVVM only) | `false` |
| `--with-di` | Generate DI container extension (MVVM only) | `false` |

## Requirements

- Swift 5.9+
- macOS 13+

## License

MIT License. See [LICENSE](LICENSE) for details.

## Author

**Vishal Gandhi** — [vishalgandhi.dev](https://vishalgandhi.dev) · [GitHub](https://github.com/vishalgandhi90)
