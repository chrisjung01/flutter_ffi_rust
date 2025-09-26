use std::ffi::CString;
use std::os::raw::c_char;

/// Returns a pointer to a C string "Hello from Rust!".
/// The caller (Dart) should treat this as read-only. In production,
/// provide a corresponding `free_string` to avoid leaks.
#[unsafe(no_mangle)]
pub extern "C" fn hello_world() -> *const c_char {
    CString::new("Hello from Rust!").unwrap().into_raw()
}

/// Adds two 32-bit integers and returns the result.
#[unsafe(no_mangle)]
pub extern "C" fn add(a: i32, b: i32) -> i32 {
    a + b
}
