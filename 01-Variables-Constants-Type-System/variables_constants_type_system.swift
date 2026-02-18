//
//  variables_constants_type_system.swift
//
//  Created by Aakash Madhavlal Gupta on 25/11/25.
//
//  This file demonstrates Swift's foundational concepts:
//  - Variables (var) and Constants (let)
//  - Type system and type inference
//  - Numeric types (Int, Double, Float, etc.)
//  - String operations and Unicode handling
//  - Type aliases for code clarity
//

import Foundation


// MARK: - let vs var - Deeper Than You Think
// ===========================================================================
/// # Understanding let vs var
///
/// Swift enforces a clear distinction between values that change and values
/// that don't. This isn't just a convention - it's a compiler-enforced rule
/// that prevents bugs and enables optimizations.
///
/// ## Key Concept:
/// - `let` creates an **immutable binding** - the reference cannot change
/// - `var` creates a **mutable binding** - the reference can be reassigned
///
/// ## Why This Matters:
/// In a banking app, an account number should never change after creation,
/// but the balance changes with every transaction. Swift catches accidental
/// modifications at compile time.

/// A constant string that cannot be reassigned.
/// Using `let` signals to other developers that this value is intentionally fixed.
let name = "Aakash"

/// A variable that can be modified throughout the program's execution.
/// The value starts at 25 but can be changed as needed.
var age = 25
age = 26  // ✅ Allowed - var can be reassigned


// MARK: - Reference Types with let
// ===========================================================================
/// # The let Surprise: Reference Types
///
/// With classes (reference types), `let` only freezes the REFERENCE,
/// not the object's contents. This is a crucial distinction that trips
/// up many developers.
///
/// ## Memory Model:
/// ```
/// let person ──────► [ Person object in heap ]
///     │                      │
///     ▼                      ▼
/// Cannot point           Contents CAN
/// elsewhere              be modified
/// ```
///
/// ## Real-World Example:
/// Think of `let` with a class like having a permanent parking spot.
/// The spot is yours forever (can't change the reference), but you can
/// change what's inside your car (object properties).

/// A simple Person class demonstrating reference type behavior.
///
/// Even when an instance is declared with `let`, its properties can be
/// modified because classes are reference types. The `let` only prevents
/// reassigning the reference to a different Person object.
///
/// - Note: This is different from structs where `let` freezes everything.
class Person {
    /// The person's name - can be modified even on `let` instances.
    var name: String
    
    /// Creates a new Person with the specified name.
    /// - Parameter name: The initial name for this person.
    init(name: String) {
        self.name = name
    }
}

// Demonstrating that let with classes doesn't freeze properties
let person = Person(name: "Aakash")
person.name = "Nehal"  // ✅ This works! Object's property can change
print(person.name)     // Output: "Nehal"
// person = Person(name: "Jane")  // ❌ Can't reassign the reference itself


// MARK: - Value Types with let
// ===========================================================================
/// # Value Types Are Completely Frozen with let
///
/// Unlike classes, when you use `let` with a struct, the ENTIRE value
/// is immutable - you cannot modify any properties.
///
/// ## Why This Difference?
/// - Structs are VALUE types: `let` freezes the value itself
/// - Classes are REFERENCE types: `let` freezes the pointer, not the data
///
/// ## SwiftUI Implication:
/// SwiftUI views are structs. When marked with `let`, they're completely
/// immutable. This is why `@State` exists - to provide mutable state
/// within an immutable struct.

/// A simple 2D point structure demonstrating value type behavior.
///
/// When a Point is declared with `let`, neither x nor y can be modified.
/// This is the expected behavior for value types in Swift.
///
/// ## Example:
/// ```swift
/// let origin = Point(x: 0, y: 0)
/// origin.x = 10  // ❌ Error! Entire struct is frozen
///
/// var movable = Point(x: 5, y: 5)
/// movable.x = 10 // ✅ Works - variable can be mutated
/// ```
struct Point {
    /// The x-coordinate of the point.
    var x: Int
    /// The y-coordinate of the point.
    var y: Int
}

let point = Point(x: 5, y: 10)
print(point)
// point.x = 30  // ❌ Error! Entire struct is immutable with let


// MARK: - Type Inference
// ===========================================================================
/// # Swift's Smart Type Inference
///
/// Swift can automatically determine a value's type from its initial value.
/// This makes code cleaner without sacrificing type safety.
///
/// ## Default Inference Rules:
/// - Whole numbers → `Int` (not Int32 or Int64)
/// - Decimal numbers → `Double` (not Float!)
/// - Text → `String`
/// - true/false → `Bool`
///
/// ## Interview Tip:
/// "Why does Swift default to Double instead of Float?"
/// Answer: Double provides ~15 digits of precision vs Float's ~6 digits,
/// and modern 64-bit processors handle Double as efficiently as Float.

/// Inferred as `Int` - Swift's default for whole numbers.
let number = 32

/// Inferred as `Double`, NOT Float!
/// This is a common interview question - Swift prefers Double for precision.
let decimal = 3.14

/// Inferred as `String`.
let text = "String"

/// Inferred as `Bool`.
let flag = true

// MARK: Explicit Type Annotation
/// Sometimes inference isn't what you want - use explicit annotation.

/// Explicitly declared as Float (Swift would infer Double).
/// Use when working with APIs that require Float, like graphics libraries.
let float: Float = 3.14

/// Explicitly declared as 32-bit integer.
/// Useful when interfacing with C APIs or optimizing memory.
let int32: Int32 = 1000


// MARK: - Numeric Types - All of Them
// ===========================================================================
/// # The Complete Numeric Type Hierarchy
///
/// Swift provides multiple integer and floating-point types for different
/// use cases. Understanding when to use each is crucial.
///
/// ## Rule of Thumb:
/// - Use `Int` for almost everything (Apple's recommendation)
/// - Use specific sizes only when required by APIs or for memory optimization
/// - Use `Double` for decimals unless you have a specific reason for Float
///
/// ## Memory Sizes:
/// | Type    | Bytes | Range                              |
/// |---------|-------|-------------------------------------|
/// | Int8    | 1     | -128 to 127                        |
/// | Int16   | 2     | -32,768 to 32,767                  |
/// | Int32   | 4     | ~±2 billion                        |
/// | Int64   | 8     | ~±9 quintillion                    |
/// | Float   | 4     | ~6 decimal digits precision        |
/// | Double  | 8     | ~15 decimal digits precision       |

// MARK: Integer Types

/// Int8: 1 byte, range -128 to 127.
/// Use for small counters or when interfacing with byte-level APIs.
let integer8: Int8 = 127

/// Int16: 2 bytes, range -32,768 to 32,767.
/// Common in audio processing (16-bit audio samples).
let integer16: Int16 = 32767

/// Int32: 4 bytes, range approximately ±2 billion.
/// Used by many older C APIs.
let integer32: Int32 = 2147483647

/// Int64: 8 bytes, can hold extremely large values.
/// Use for file sizes, timestamps, or very large counts.
let integer64: Int64 = 9223372036854775807

/// Int: Platform-dependent size (64-bit on modern devices).
/// This is the DEFAULT choice for integers in Swift.
let integer: Int = 100

// MARK: Unsigned Integers

/// UInt8: 0 to 255, perfect for byte-level operations.
/// Common in image processing (pixel values 0-255).
let uint8: UInt8 = 255

/// UInt: Unsigned platform integer.
/// Generally avoid - only use when you specifically need unsigned behavior.
let uint: UInt = 100

// MARK: Floating Point Types

/// Float: 32-bit floating point, ~6 decimal digits precision.
/// Use when memory is constrained or interfacing with graphics APIs.
let float_B: Float = 3.14159

/// Double: 64-bit floating point, ~15 decimal digits precision.
/// The DEFAULT choice for decimal numbers in Swift.
let decimal_B: Double = 3.141592653589793

// MARK: Type Mixing is NOT Allowed
/// # Swift's Strict Type Safety
///
/// Swift never implicitly converts between numeric types.
/// This prevents subtle bugs that occur in other languages.
///
/// ## Example of a Bug This Prevents:
/// In C: `int x = 1000000; short y = x;` silently truncates!
/// In Swift: This would be a compile-time error.

let intA: Int = 10
let doubleA: Double = 20

// let result = intA + doubleA  // ❌ Error! Can't mix types
let result = Double(intA) + doubleA  // ✅ Explicit conversion required
print(result)  // Output: 30.0


// MARK: - String Deep Dive
// ===========================================================================
/// # Strings in Swift - Unicode Done Right
///
/// Swift strings are much more sophisticated than in most languages.
/// They're fully Unicode-compliant, value types, and collection-like.
///
/// ## Key Characteristics:
/// - Value type (copied on assignment, but with copy-on-write optimization)
/// - Full Unicode support (emoji, international characters)
/// - Not indexed by integers (because of Unicode complexity)
///
/// ## Why No Integer Indexing?
/// Consider: "👨‍👩‍👧‍👦" looks like one character to humans, but it's actually
/// 25 bytes of UTF-8 data! Integer indexing would be misleading.

/// A simple string literal.
let simple = "Hello world"

/// Multi-line string literal.
/// The indentation is relative to the closing triple quotes.
/// This is perfect for JSON, HTML, or formatted text.
let multiline = """
This is a multi-line string.
    It preserves line breaks.
    Indentation relative to closing quotes.
"""

// MARK: String Interpolation
/// # Embedding Values in Strings
///
/// Swift's string interpolation is powerful and type-safe.
/// Use \(expression) to embed any value or expression.

let name_2 = "Aakash"
let age_2 = 26

/// Basic interpolation - embedding variables directly.
print("My name is \(name) and my age is \(age)")

/// Complex expressions in interpolation.
/// You can call functions, perform calculations, or format values.
let price = 99.9999
let formatted = "FormattedPrice: \(String(format: "%.2f", price))"
print("\(formatted)")  // Output: FormattedPrice: 100.00

// MARK: String as Collection
/// # String Collection Properties
///
/// Strings behave like collections of Characters, with some important
/// caveats due to Unicode handling.

let text_2 = "Swift"

/// Get the character count. O(n) operation due to Unicode!
print("Text count \(text_2.count)")

/// Check if string is empty. O(1) operation.
print("Text is empty \(text_2.isEmpty)")

/// Get first character (optional - might be nil for empty string).
print("Text first \(String(describing: text_2.first))")

/// Get last character (optional).
print("Text last \(String(describing: text_2.last))")

// MARK: String Indexing
/// # Why You Can't Use text[0]
///
/// Swift strings use String.Index instead of integers because
/// Unicode characters can span multiple bytes.

/// Access the first character using startIndex.
print("First char \(text_2[text_2.startIndex])")

// MARK: Unicode Complexity
/// # Unicode: Why String Indexing is Complex
///
/// This emoji is ONE character to humans but 25 bytes in UTF-8.
/// This is why Swift doesn't allow simple integer indexing.

let emoji = "👨‍👩‍👧‍👦"
print(emoji.count)      // 1 - One grapheme cluster (human-visible character)
print(emoji.utf8.count) // 25 - Twenty-five bytes in UTF-8 encoding!

// MARK: String Manipulation
/// # Common String Operations
///
/// Swift provides rich string manipulation capabilities.
/// Most operations return new strings (immutable by default).

var mutable = "Hello"

/// Append text to the end of the string.
mutable.append(" World")
print(mutable)  // "Hello World"

/// Insert a character at a specific position.
mutable.insert("!", at: mutable.endIndex)
print(mutable)  // "Hello World!"

/// Case conversion - returns new strings.
print(mutable.lowercased())  // "hello world!"
print(mutable.uppercased())  // "HELLO WORLD!"

/// Replace occurrences of a substring.
let mutable_2 = mutable.replacingOccurrences(of: "World", with: "Swift")
print(mutable_2)  // "Hello Swift!"

// MARK: Substrings
/// # Efficient String Slicing
///
/// When you slice a string, you get a Substring that shares memory
/// with the original. Convert to String only when you need to store it.

let greeting = "Hello, world!"
let index = greeting.firstIndex(of: ",") ?? greeting.endIndex
let substring = greeting[..<index]  // Type: Substring (shares memory)
print(substring)  // "Hello"
let newString = String(substring)   // Convert to String for storage

// MARK: String Splitting
/// Split a string by a separator into an array of substrings.
let csv = "apple,banana,cherry"
let fruits = csv.split(separator: ",")
print(fruits)  // ["apple", "banana", "cherry"]

// MARK: String Checking
/// # Prefix, Suffix, and Contains
///
/// These methods are useful for validation and filtering.

let email = "aakash@example.com"
print(email.hasPrefix("aakash"))  // true - starts with "aakash"
print(email.hasSuffix(".com"))    // true - ends with ".com"
print(email.contains("@"))        // true - contains "@"


// MARK: - Type Aliases
// ===========================================================================
/// # Type Aliases: Meaningful Names for Types
///
/// Type aliases create alternative names for existing types.
/// They don't create new types - just new names for clarity.
///
/// ## When to Use:
/// - Complex closure signatures
/// - Domain-specific naming (UserID, Kilometers)
/// - Reducing repetition in generics
///
/// ## Benefits:
/// - Improves code readability
/// - Documents intent
/// - Makes refactoring easier

/// A type alias for user identifiers.
/// Now function signatures clearly show what kind of String is expected.
typealias UserId = String

/// A type alias for a common completion handler pattern.
/// Instead of writing the full signature everywhere, use this name.
typealias CompletionHandler = (Result<Data, Error>) -> Void

/// A type alias for JSON dictionaries.
/// Common when working with untyped JSON data.
typealias JSONDictionary = [String: Any]

/// A function using type aliases for clarity.
///
/// Compare this:
/// `func fetchUser(id: String, completion: (Result<Data, Error>) -> Void)`
///
/// To this:
/// `func fetchUser(id: UserId, completion: CompletionHandler)`
///
/// The second version clearly communicates intent.
///
/// - Parameters:
///   - id: The unique identifier for the user to fetch.
///   - completion: A closure called when the fetch completes.
func fetchUser(id: UserId, completion: CompletionHandler) {
    print("Fetching user: \(id)")
    // In real code, you'd make a network request here
}
