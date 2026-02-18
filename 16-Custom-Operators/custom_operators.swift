//
//  custom_operators.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 21/12/25.
//

import Foundation

// =============================================================================
// MARK: - CUSTOM OPERATORS: EXTENDING SWIFT'S SYNTAX
// =============================================================================
//
// Philosophy: Swift allows you to define custom operators and overload existing
// ones. Use sparingly - only when it significantly improves code clarity.
//
// Operator Types:
// - Prefix: Before operand (!a, -a)
// - Infix: Between operands (a + b)
// - Postfix: After operand (a!)
//
// Existing Operators You Can Overload:
// - Arithmetic: +, -, *, /, %
// - Comparison: ==, !=, <, >, <=, >=
// - Logical: !, &&, ||
// - Bitwise: &, |, ^, ~, <<, >>
// - Assignment compound: +=, -=, *=, /=
//
// ⚠️ Warning: Overuse of custom operators can make code hard to read.
//    Only create them when the meaning is immediately obvious.
//
// =============================================================================


// MARK: - Overloading Existing Operators

/// A 2D vector with overloaded arithmetic operators.
///
/// Operator overloading is implemented as static functions.
/// The function signature determines prefix, infix, or postfix.
///
/// ## Supported Operations
/// - Addition: `v1 + v2`
/// - Subtraction: `v1 - v2`
/// - Scalar multiplication: `v * 2.0` or `2.0 * v`
/// - Negation: `-v`
/// - Dot product: `v1 * v2` (returns Double)
struct Vector2D: Equatable {
    var x: Double
    var y: Double
    
    /// Adds two vectors component-wise.
    /// - Returns: A new vector with summed components.
    static func + (lhs: Vector2D, rhs: Vector2D) -> Vector2D {
        Vector2D(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }
    
    /// Subtracts the second vector from the first.
    /// - Returns: A new vector with the difference.
    static func - (lhs: Vector2D, rhs: Vector2D) -> Vector2D {
        Vector2D(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }
    
    /// Multiplies a vector by a scalar.
    /// - Returns: A new scaled vector.
    static func * (vector: Vector2D, scalar: Double) -> Vector2D {
        Vector2D(x: vector.x * scalar, y: vector.y * scalar)
    }
    
    /// Multiplies a scalar by a vector (commutative).
    static func * (scalar: Double, vector: Vector2D) -> Vector2D {
        vector * scalar  // Reuse above
    }
    
    /// Adds another vector to this one in place.
    static func += (lhs: inout Vector2D, rhs: Vector2D) {
        lhs = lhs + rhs
    }
    
    /// Negates a vector (prefix operator).
    /// - Returns: A new vector with negated components.
    static prefix func - (vector: Vector2D) -> Vector2D {
        Vector2D(x: -vector.x, y: -vector.y)
    }
    
    /// Computes the dot product of two vectors.
    /// - Returns: The scalar dot product.
    static func * (lhs: Vector2D, rhs: Vector2D) -> Double {
        lhs.x * rhs.x + lhs.y * rhs.y
    }
}

let v1 = Vector2D(x: 3, y: 4)
let v2 = Vector2D(x: 1, y: 2)

let sum = v1 + v2           // Vector2D(x: 4, y: 6)
let scaled = v1 * 2.0       // Vector2D(x: 6, y: 8)
let negated = -v1           // Vector2D(x: -3, y: -4)
let dotProduct: Double = v1 * v2  // 11.0 (3*1 + 4*2)


// MARK: - Overloading Comparison Operators

/// A semantic version with comparison support.
///
/// Conforms to `Comparable` which requires implementing `<` and `==`.
/// Swift automatically provides `<=`, `>`, and `>=`.
///
/// ## Comparison Order
/// 1. Major version
/// 2. Minor version (if major equal)
/// 3. Patch version (if minor equal)
struct Version: Comparable {
    let major: Int
    let minor: Int
    let patch: Int
    
    /// Compares two versions for less-than relationship.
    static func < (lhs: Version, rhs: Version) -> Bool {
        if lhs.major != rhs.major { return lhs.major < rhs.major }
        if lhs.minor != rhs.minor { return lhs.minor < rhs.minor }
        return lhs.patch < rhs.patch
    }
    
    /// Checks if two versions are equal.
    static func == (lhs: Version, rhs: Version) -> Bool {
        lhs.major == rhs.major && lhs.minor == rhs.minor && lhs.patch == rhs.patch
    }
}

let v1_0_0 = Version(major: 1, minor: 0, patch: 0)
let v1_2_0 = Version(major: 1, minor: 2, patch: 0)
let v2_0_0 = Version(major: 2, minor: 0, patch: 0)

print(v1_0_0 < v1_2_0)   // true
print(v2_0_0 > v1_2_0)   // true
print(v1_0_0 <= v1_0_0)  // true (automatically derived)


// MARK: - Custom Operators: Optional Assignment

/// Declares a custom infix operator for optional assignment.
///
/// Operator declarations specify:
/// - Position (infix, prefix, postfix)
/// - Precedence group (determines evaluation order)
infix operator ??= : AssignmentPrecedence

/// Assigns rhs to lhs only if lhs is currently nil.
///
/// ## Usage
/// ```swift
/// var name: String? = nil
/// name ??= "Default"  // name is now "Default"
/// name ??= "Other"    // name is still "Default"
/// ```
func ??= <T>(lhs: inout T?, rhs: T?) {
    if lhs == nil {
        lhs = rhs
    }
}

/// Assigns rhs to lhs (non-optional) if rhs is not nil.
func ??= <T>(lhs: inout T, rhs: T?) {
    if let value = rhs {
        lhs = value
    }
}

var name: String? = nil
name ??= "Default"
print(name as Any)  // Optional("Default")

name ??= "Another"
print(name as Any)  // Optional("Default") - unchanged


// MARK: - Custom Operators: Throwing Nil Coalescing

/// Declares an operator for nil-coalescing with error throwing.
infix operator ?!: NilCoalescingPrecedence

/// Unwraps an optional or throws the provided error.
///
/// Cleaner alternative to guard-let when you want to throw.
///
/// ## Usage
/// ```swift
/// let value = try optionalValue ?! MyError.valueWasNil
/// ```
///
/// - Parameters:
///   - optional: The optional value to unwrap.
///   - error: The error to throw if nil.
/// - Returns: The unwrapped value.
/// - Throws: The provided error if optional is nil.
func ?! <T>(optional: T?, error: Error) throws -> T {
    guard let value = optional else {
        throw error
    }
    return value
}

enum MyError: Error {
    case valueWasNil
}

let optionalValue: Int? = nil
// let value = try optionalValue ?! MyError.valueWasNil  // Throws


// MARK: - Custom Operators: String Repetition

/// Overloads `*` for string repetition.
///
/// - Parameters:
///   - string: The string to repeat.
///   - times: Number of repetitions.
/// - Returns: The repeated string.
func * (string: String, times: Int) -> String {
    String(repeating: string, count: times)
}

/// Overloads `*` for string repetition (reversed parameters).
func * (times: Int, string: String) -> String {
    string * times
}

print("Ha" * 3)   // "HaHaHa"
print(3 * "Ho")   // "HoHoHo"


// MARK: - Custom Operators: Array Concatenation with Deduplication

/// Declares an operator for array concatenation with deduplication.
infix operator +| : AdditionPrecedence

/// Concatenates two arrays, excluding duplicates from the second.
///
/// Preserves order: all of lhs, then unique items from rhs.
///
/// ## Usage
/// ```swift
/// [1, 2, 3] +| [2, 3, 4, 5]  // [1, 2, 3, 4, 5]
/// ```
///
/// - Parameters:
///   - lhs: The first array.
///   - rhs: The second array (duplicates excluded).
/// - Returns: Combined array with unique elements.
func +| <T: Equatable>(lhs: [T], rhs: [T]) -> [T] {
    var result = lhs
    for item in rhs where !result.contains(item) {
        result.append(item)
    }
    
    return result
}

let array1 = [1, 2, 3]
let array2 = [2, 3, 4, 5]
print(array1 +| array2)  // [1, 2, 3, 4, 5]


// MARK: - Operator Best Practices

/*
 ┌─────────────────────────────────────────────────────────────────────────┐
 │                    OPERATOR BEST PRACTICES                              │
 ├─────────────────────────────────────────────────────────────────────────┤
 │                                                                         │
 │  DO:                                                                    │
 │  ✅ Use standard operators (+, -, *, /) for math-like operations       │
 │  ✅ Use intuitive symbols (** for power, √ for sqrt)                   │
 │  ✅ Always document custom operators thoroughly                        │
 │  ✅ Consider if a method would be clearer                              │
 │  ✅ Keep custom operators domain-specific                              │
 │                                                                         │
 │  DON'T:                                                                 │
 │  ❌ Change the expected meaning of standard operators                  │
 │  ❌ Create operators that are hard to type (avoid unicode)             │
 │  ❌ Use operators for side effects (should be pure)                    │
 │  ❌ Create too many custom operators (hard to learn)                   │
 │  ❌ Use operators just because you can                                 │
 │                                                                         │
 │  PRECEDENCE GROUPS:                                                     │
 │  • AssignmentPrecedence     - Lowest (=, +=, etc.)                     │
 │  • TernaryPrecedence        - ? :                                      │
 │  • NilCoalescingPrecedence  - ??                                       │
 │  • ComparisonPrecedence     - ==, <, >, etc.                           │
 │  • AdditionPrecedence       - +, -                                     │
 │  • MultiplicationPrecedence - *, /                                     │
 │  • BitwiseShiftPrecedence   - <<, >>                                   │
 │                                                                         │
 └─────────────────────────────────────────────────────────────────────────┘
 
 GOLDEN RULE:
 If you have to explain what an operator does, consider using a method instead.
 */
