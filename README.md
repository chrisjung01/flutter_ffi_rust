# Flutter + Rust FFI Demo

FFI = Foreign Function Interface

This project demonstrates how to call Rust functions from Flutter using FFI.

We implement two simple functions in Rust:
- `hello_world`: returns a string from Rust
- `add`: returns the sum of two integers

These are then called from Flutter via the Dart FFI bindings.

## Prerequisites

- Flutter: see [Install Flutter](https://flutter.dev/docs/get-started/install)
- Rust toolchain: see [Install Rust](https://www.rust-lang.org/tools/install)
- Android SDK + NDK (via Android Studio or `sdkmanager`)
- `cargo-ndk` (helper for building Rust libs for Android)

Install `cargo-ndk`:
```bash
cargo install cargo-ndk
```

## Project Layout

- `native/`: Rust library crate producing a `cdylib`
- `lib/`: Flutter/Dart code with FFI bridge

## Build Rust for Android

From the `native` folder:

```bash
cargo ndk -t arm64-v8a -o ../android/app/src/main/jniLibs build --release
```

This places the library at:
```
android/app/src/main/jniLibs/arm64-v8a/libnative.so
```

Add more targets as needed (e.g., `armeabi-v7a`, `x86_64`).

### Android: Build & Copy Options

There are two ways to get the `.so` into your Flutter app for Android:

1) Using cargo-ndk (auto-copy)

```bash
cd native
cargo ndk \
  -t arm64-v8a \
  -o ../android/app/src/main/jniLibs \
  build --release
```

This will produce and copy:

```
android/app/src/main/jniLibs/arm64-v8a/libnative.so
```

Add more ABIs as needed (repeat `-t`): `armeabi-v7a`, `x86_64`, `x86`.

2) Manual copy (if you built without cargo-ndk output dir)

If you ran a plain `cargo build --release` inside `native`, the `.so` will be under `native/target/<triple>/release/`. For example on Linux host building for Android arm64:

```bash
# Example path; adjust the triple to your setup
cp native/target/aarch64-linux-android/release/libnative.so \
  android/app/src/main/jniLibs/arm64-v8a/
```

Make sure the destination directory exists:

```bash
mkdir -p android/app/src/main/jniLibs/arm64-v8a
```

## Rust API (`native/src/lib.rs`)

```rust
use std::ffi::CString;
use std::os::raw::c_char;

#[no_mangle]
pub extern "C" fn hello_world() -> *const c_char {
    CString::new("Hello from Rust!").unwrap().into_raw()
}

#[no_mangle]
pub extern "C" fn add(a: i32, b: i32) -> i32 { a + b }
```

## Dart FFI (`lib/rust_bridge.dart`)

```dart
import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';

typedef HelloWorldNative = Pointer<Utf8> Function();
typedef HelloWorldDart = Pointer<Utf8> Function();

typedef AddNative = Int32 Function(Int32 a, Int32 b);
typedef AddDart = int Function(int a, int b);

class RustBindings {
  late DynamicLibrary _lib;
  late HelloWorldDart helloWorld;
  late AddDart add;

  RustBindings() {
    if (Platform.isAndroid || Platform.isLinux) {
      _lib = DynamicLibrary.open("libnative.so");
    } else if (Platform.isIOS) {
      _lib = DynamicLibrary.process();
    } else if (Platform.isMacOS) {
      _lib = DynamicLibrary.open("libnative.dylib");
    } else if (Platform.isWindows) {
      _lib = DynamicLibrary.open("native.dll");
    }

    helloWorld = _lib
        .lookup<NativeFunction<HelloWorldNative>>("hello_world")
        .asFunction();

    add = _lib
        .lookup<NativeFunction<AddNative>>("add")
        .asFunction();
  }

  // Optional convenience wrappers:
  String hello() => helloWorld().cast<Utf8>().toDartString();
  int addNumbers(int a, int b) => add(a, b);
}
```

## Run the app

```bash
flutter run
```

You should see:
- Hello from Rust!
- 5 + 7 = 12

## Notes

- Strings returned from Rust should ideally be freed from Dart via another Rust function.
- iOS/macOS require different build steps (static lib / xcframework).

## What else you need to know? 

because we return just a pointer to the string, Rust will not handle the cleanup. Therefore you need to hande a free function like:

```rust
#[no_mangle]
pub extern "C" fn free_string(ptr: *mut std::os::raw::c_char) {
    if ptr.is_null() { return; }
    unsafe { let _ = std::ffi::CString::from_raw(ptr); }
}
```
This will clean up the native resources and you have no memory leaks. 