//
//  functions.swift
//
//  Created by Aakash Madhavlal Gupta on 01/12/25.
//
//  This file demonstrates Swift function syntax and features:
//  - Basic function declaration
//  - Argument labels and parameter names
//  - Default and variadic parameters
//  - inout parameters
//  - Function types and functions as values
//  - Nested functions
//  - @discardableResult
//

import Foundation


// MARK: - Basic Function Syntax
// ===========================================================================
/// # Function Declaration Basics
///
/// Swift functions follow the pattern:
/// ```
/// func name(externalName internalName: Type) -> ReturnType
/// ```

/// A simple function with no parameters or return value.
///
/// Functions that don't return anything implicitly return Void.
func greet() {
    print("Hello World")
}
greet()


/// A function that returns a value.
///
/// - Returns: A greeting string.
func getGreeting() -> String {
    return "Hello World"
}
print(getGreeting())


/// Single-expression functions can omit the return keyword.
///
/// - Returns: A greeting string.
func getGreeting2() -> String {
    "Hello World"  // Implicit return
}
print(getGreeting2())


// MARK: - Parameters
// ===========================================================================
/// # Functions with Parameters

/// Greets a person by name.
///
/// - Parameter name: The name to greet.
func greet(name: String) {
    print("Hello \(name)")
}
greet(name: "Aakash")


/// Greets a person multiple times.
///
/// - Parameters:
///   - name: The name to greet.
///   - times: Number of times to repeat the greeting.
func greet(name: String, times: Int) {
    for _ in 0..<times {
        print("Hello \(name)")
    }
}
greet(name: "Aakash", times: 3)


// MARK: - Argument Labels
// ===========================================================================
/// # External vs Internal Parameter Names
///
/// Swift allows different names for the call site (external) and
/// the function body (internal).

/// Greets a person from a city.
///
/// - Parameters:
///   - name: External label is "person", internal name is "name".
///   - city: External label is "from", internal name is "city".
func greet(person name: String, from city: String) {
    // Inside the function, use 'name' and 'city'
    print("Hello, \(name) from \(city)")
}
// At call site, use 'person' and 'from'
// greet(person: "Aakash", from: "Mumbai")


// MARK: Omitting Argument Labels
/// Use underscore to remove the external label requirement.
/// Common for mathematical operations or when meaning is obvious.

/// Adds two integers.
///
/// - Parameters:
///   - a: First operand.
///   - b: Second operand.
/// - Returns: The sum of a and b.
func add(_ a: Int, _ b: Int) -> Int {
    return a + b
}
print(add(5, 3))  // Cleaner than add(a: 5, b: 3)


/// Multiplies a factor by a value.
///
/// - Parameters:
///   - factor: The multiplicand.
///   - value: The multiplier.
/// - Returns: The product.
func multiply(factor: Int, by value: Int) -> Int {
    return factor * value
}
print(multiply(factor: 5, by: 3))


// MARK: - Default Parameters
// ===========================================================================
/// # Parameters with Default Values
///
/// Default values allow callers to omit parameters.
/// Parameters with defaults should generally come after required ones.

/// Greets with customizable name and punctuation.
///
/// - Parameters:
///   - name: The name to greet. Defaults to "Guest".
///   - punctuation: The punctuation to use. Defaults to "!".
func greet(name: String = "Guest", punctuation: String = "!") {
    print("Hello, \(name)\(punctuation)")
}

greet()                                  // "Hello, Guest!"
greet(name: "Aakash")                    // "Hello, Aakash!"
greet(punctuation: "?")                  // "Hello, Guest?"
greet(name: "Aakash", punctuation: ".")  // "Hello, Aakash."


// MARK: - Variadic Parameters
// ===========================================================================
/// # Accepting Variable Number of Arguments
///
/// Variadic parameters accept zero or more values.
/// Inside the function, they become an Array.

/// Sums any number of integers.
///
/// - Parameter numbers: Zero or more integers to sum.
/// - Returns: The sum of all provided numbers.
func sum(_ numbers: Int...) -> Int {
    return numbers.reduce(0, +)  // numbers is [Int] inside
}

print(sum())           // 0
print(sum(1, 2, 3))    // 6
print(sum(1, 2, 3, 4, 5))  // 15


// MARK: - inout Parameters
// ===========================================================================
/// # Modifying Parameters
///
/// By default, parameters are constants (let). inout allows modification
/// of the original value passed to the function.

/// Doubles a number in place.
///
/// Without inout, we couldn't modify the parameter.
/// The caller must use & to indicate pass-by-reference.
///
/// - Parameter number: The number to double (modified in place).
func double(number: inout Int) {
    number = number * 2
}

var value = 10
double(number: &value)  // Must use & to pass inout
print(value)  // 20


/// Swaps two values using generics and inout.
///
/// This is a classic example of inout usage. Swift has a built-in
/// swap function (Swift.swap) that does the same thing.
///
/// - Parameters:
///   - a: First value (will become b's value).
///   - b: Second value (will become a's value).
func swap<T>(_ a: inout T, _ b: inout T) {
    let temp = a
    a = b
    b = temp
}

var x = 1, y = 2
swap(&x, &y)
print(x, y)  // 2, 1

// Swift has a built-in swap function
Swift.swap(&x, &y)
print(x, y)  // 1, 2


// MARK: - Function Types
// ===========================================================================
/// # Functions as Values
///
/// Every function has a type based on its parameters and return type.
/// Functions can be assigned to variables and passed around.

/// The function `add` has type (Int, Int) -> Int.
let operation: (Int, Int) -> Int = add
print(operation(3, 5))  // 8


// MARK: - Functions as Parameters
// ===========================================================================
/// # Passing Functions to Other Functions
///
/// This enables powerful patterns like callbacks, strategy pattern,
/// and higher-order functions.

/// Applies an operation to two integers.
///
/// - Parameters:
///   - operation: A function that takes two Ints and returns an Int.
///   - a: First operand.
///   - b: Second operand.
/// - Returns: The result of applying operation to a and b.
func apply(_ operation: (Int, Int) -> Int, to a: Int, and b: Int) -> Int {
    return operation(a, b)
}

func add_2(_ a: Int, _ b: Int) -> Int { a + b }
func multiply_2(_ a: Int, _ b: Int) -> Int { a * b }

print(apply(add_2, to: 5, and: 3))      // 8
print(apply(multiply_2, to: 5, and: 4)) // 20


// MARK: - Function Returning Function
// ===========================================================================
/// # Functions That Return Functions
///
/// Functions can return other functions, enabling factory patterns.

/// Creates a multiplier function.
///
/// - Parameter factor: The factor to multiply by.
/// - Returns: A function that multiplies its input by the factor.
func makeMultiplier(factor: Int) -> (Int) -> Int {
    return { number in
        number * factor
    }
}

let triple = makeMultiplier(factor: 3)
print(triple(10))  // 30


// MARK: - Nested Functions
// ===========================================================================
/// # Functions Inside Functions
///
/// Nested functions are only visible within their enclosing function.
/// They can capture values from the enclosing scope.

/// Chooses an operation based on a boolean flag.
///
/// The nested functions are implementation details, hidden from callers.
///
/// - Parameter shouldAdd: Whether to return addition or subtraction.
/// - Returns: A function that performs the chosen operation.
func chooseOperation(shouldAdd: Bool) -> (Int, Int) -> Int {
    // Nested functions - only accessible within chooseOperation
    func add_3(_ a: Int, _ b: Int) -> Int { a + b }
    func subtract(_ a: Int, _ b: Int) -> Int { a - b }
    
    return shouldAdd ? add_3 : subtract
}

let chosenOperation = chooseOperation(shouldAdd: true)
print(chosenOperation(10, 5))  // 15


// MARK: - @discardableResult
// ===========================================================================
/// # Silencing Unused Return Value Warnings
///
/// By default, Swift warns if you ignore a function's return value.
/// @discardableResult suppresses this warning.

/// Adds two numbers.
///
/// Without @discardableResult, this would warn when result is unused.
func add_4(_ a: Int, _ b: Int) -> Int {
    return a + b
}
// add_4(5, 3)  // Warning: Result of call unused

/// Adds two numbers (result can be ignored without warning).
@discardableResult
func addSilent(_ a: Int, _ b: Int) -> Int {
    return a + b
}
addSilent(5, 3)  // No warning


// MARK: Builder Pattern Example
/// # Common Use Case: Fluent/Builder APIs
///
/// @discardableResult is common in builder patterns where methods
/// return self for chaining, but the intermediate returns aren't stored.

class Builder {
    private var name: String = ""
    private var age: Int = 0
    
    /// Sets the name and returns self for chaining.
    @discardableResult
    func setName(_ name: String) -> Builder {
        self.name = name
        return self
    }
    
    /// Sets the age and returns self for chaining.
    @discardableResult
    func setAge(_ age: Int) -> Builder {
        self.age = age
        return self
    }
}

// Can chain without storing each intermediate result
Builder()
    .setName("Aakash")
    .setAge(26)
