# test_package

A Flutter package providing a customizable counter widget with increment functionality and Material Design support.

## Features

- `CounterPage` widget with a built-in tap counter
- Material Design styling with a customizable app bar title
- Floating action button to increment the counter

## Getting Started

Add `test_package` to your `pubspec.yaml`:

```yaml
dependencies:
  test_package: ^1.0.0
```

Then run:

```sh
flutter pub get
```

## Usage

```dart
import 'package:test_package/test_package.dart';

MaterialApp(
  home: CounterPage(title: 'My Counter'),
)
```

## Additional Information

For issues and feature requests, please file them on the
[issue tracker](https://github.com/yourusername/test_package/issues).

Contributions are welcome — open a pull request on
[GitHub](https://github.com/yourusername/test_package).
