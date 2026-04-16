import 'package:flutter/material.dart';

/// A stateful widget that displays a counter with an increment button.
///
/// The counter starts at zero and increments each time the floating
/// action button is pressed.
///
/// Example usage:
/// ```dart
/// MaterialApp(
///   home: CounterPage(title: 'My Counter'),
/// )
/// ```
class CounterPage extends StatefulWidget {
  /// Creates a [CounterPage] with the given [title].
  const CounterPage({super.key, required this.title});

  /// The title displayed in the app bar.
  final String title;

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
