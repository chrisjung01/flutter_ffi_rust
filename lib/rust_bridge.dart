import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';

typedef HelloWorldNative = Pointer<Utf8> Function();
typedef HelloWorldDart = Pointer<Utf8> Function();

typedef AddNative = Int32 Function(Int32 a, Int32 b);
typedef AddDart = int Function(int a, int b);

class RustBindings {
  late DynamicLibrary _lib;

  // Raw FFI functions as obtained from the native library
  late HelloWorldDart helloWorld;
  late AddDart add;

  RustBindings() {
    if (Platform.isAndroid) {
      _lib = DynamicLibrary.open("libnative.so");
    } else if (Platform.isIOS) {
      _lib = DynamicLibrary.process();
    } else if (Platform.isMacOS) {
      _lib = DynamicLibrary.open("libnative.dylib");
    } else if (Platform.isWindows) {
      _lib = DynamicLibrary.open("native.dll");
    } else if (Platform.isLinux) {
      _lib = DynamicLibrary.open("libnative.so");
    }

    helloWorld = _lib
        .lookup<NativeFunction<HelloWorldNative>>("hello_world")
        .asFunction();

    add = _lib
        .lookup<NativeFunction<AddNative>>("add")
        .asFunction();
  }

  // Convenience wrappers to keep main.dart simpler and ensure
  // UTF-8 conversion happens in one place.
  String hello() {
    return helloWorld().cast<Utf8>().toDartString();
  }

  int addNumbers(int a, int b) {
    return add(a, b);
  }
}
