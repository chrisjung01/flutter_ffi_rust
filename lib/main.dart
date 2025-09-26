import 'package:flutter/material.dart';
import 'rust_bridge.dart';
import 'package:ffi/ffi.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final rust = RustBindings();

    final hello = rust.helloWorld().cast<Utf8>().toDartString();
    final sum = rust.add(5, 7);

    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text("Flutter + Rust FFI")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(hello, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 20),
              Text("5 + 7 = $sum", style: const TextStyle(fontSize: 20)),
            ],
          ),
        ),
      ),
    );
  }
}
