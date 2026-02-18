//
//  closures.swift
//
//  Created by Aakash Madhavlal Gupta on 01/12/25.
//
//  This file demonstrates Swift's closure syntax and behavior:
//  - Closure syntax evolution (verbose to shorthand)
//  - Trailing closure syntax
//  - Capturing values from surrounding scope
//  - @escaping and @autoclosure attributes
//  - Memory management with capture lists
//

import Foundation


// MARK: - Understanding Closures
// ===========================================================================
/// # What Are Closures?
///
/// Closures are self-contained blocks of functionality that can be passed
/// around and used in your code. They can capture and store references to
/// variables and constants from the surrounding context.
///
/// ## The Three Forms:
/// 1. Global functions: Named, don't capture values
/// 2. Nested functions: Named, capture from enclosing function
/// 3. Closure expressions: Unnamed, capture from surrounding context
///
/// ## Closure Type Syntax:
/// ```
/// (Parameters) -> ReturnType
/// ```


// MARK: - Closure Syntax Evolution
// ===========================================================================
/// # From Verbose to Shorthand
///
/// Swift allows progressively simpler closure syntax. All five forms
/// below are EQUIVALENT - choose based on clarity.

/// Full explicit syntax - types and return specified.
let add: (Int, Int) -> Int = { (a: Int, b: Int) -> Int in
    return a + b
}

/// Inferred parameter types from the type annotation.
let add2: (Int, Int) -> Int = { a, b in
    return a + b
}

/// Implicit return for single-expression closures.
let add3: (Int, Int) -> Int = { a, b in a + b }

/// Shorthand argument names ($0, $1, $2, ...).
/// Best for simple, obvious operations.
let add4: (Int, Int) -> Int = { $0 + $1 }

/// Operator as closure - when the operation IS the operator.
let add5: (Int, Int) -> Int = (+)

// All five produce the same result!


// MARK: - Trailing Closure Syntax
// ===========================================================================
/// # Cleaner Syntax for Last Parameter Closures
///
/// When a closure is the LAST parameter, it can be written outside
/// the parentheses. This is the standard style in Swift.

let numbers = [1, 2, 3, 4, 5]

/// Without trailing closure - closure inside parentheses.
let doubled1 = numbers.map({ $0 * 2 })

/// With trailing closure - cleaner, preferred style.
let doubled2 = numbers.map { $0 * 2 }


// MARK: Multiple Trailing Closures (Swift 5.3+)
/// When a function has multiple closure parameters, you can use
/// multiple trailing closures for cleaner syntax.
///
/// Example (not runnable - just showing syntax):
/// ```swift
/// func performRequest(
///     onSuccess: (Data) -> Void,
///     onFailure: (Error) -> Void
/// ) { }
///
/// performRequest { data in
///     print("Got data: \(data)")
/// } onFailure: { error in
///     print("Error: \(error)")
/// }
/// ```


// MARK: - Capturing Values
// ===========================================================================
/// # Closures Remember Their Context
///
/// Closures can capture and store references to variables from their
/// surrounding scope. The captured variables persist even after the
/// original scope has ended.

/// Creates and returns a counter closure.
///
/// Each call to `makeCounter()` creates a NEW counter with its own
/// independent state. The returned closure captures the `count` variable
/// and keeps it alive.
///
/// - Returns: A closure that increments and returns a count.
func makeCounter() -> () -> Int {
    var count = 0  // Local variable - will be captured
    
    let increment: () -> Int = {
        count += 1  // Captures 'count' from enclosing scope
        return count
    }
    
    return increment
}

// Each counter has its own independent state
let counter1 = makeCounter()
print(counter1())  // 1
print(counter1())  // 2
print(counter1())  // 3

let counter2 = makeCounter()  // Independent counter
print(counter2())  // 1 (starts fresh)


// MARK: - Closures Are Reference Types
// ===========================================================================
/// # Assigning Closures Shares the Same Instance
///
/// Unlike structs, when you assign a closure to another variable,
/// both variables reference the SAME closure (and shared captured state).

let alsoCounter1 = counter1  // Both reference same closure!
print(alsoCounter1())  // 4 (continues from counter1)
print(counter1())      // 5


// MARK: - @escaping Closures
// ===========================================================================
/// # Closures That Outlive the Function
///
/// By default, closures are "non-escaping" - they're called before the
/// function returns. @escaping marks closures that might be called AFTER
/// the function returns.

/// A simple non-escaping closure - called immediately.
/// - Parameter completion: Called before the function returns.
func doSomething(completion: () -> Void) {
    completion()  // Called immediately
}

/// A manager that stores handlers for later execution.
///
/// Must use @escaping because the closure is stored in a property
/// and called after the function returns.
class RequestManager {
    /// Storage for completion handlers.
    var completionHandlers: [() -> Void] = []
    
    /// Adds a handler to be run later.
    ///
    /// - Parameter handler: Must be @escaping because it's stored.
    func addHandler(_ handler: @escaping () -> Void) {
        completionHandlers.append(handler)
    }
    
    /// Runs all stored handlers.
    func runAll() {
        completionHandlers.forEach { $0() }
    }
}


// MARK: Common @escaping Scenarios
/// # When @escaping is Required
///
/// 1. Closure stored in a property
/// 2. Closure passed to async operation (GCD, network calls)
/// 3. Closure captured by another escaping closure
/// 4. Closure returned from the function

/// Simulates an async network fetch.
///
/// @escaping is required because the closure is called after
/// the function returns (inside DispatchQueue.async).
///
/// - Parameter completion: Called when data is ready.
func fetchData(completion: @escaping (Data?) -> Void) {
    DispatchQueue.global().async {
        // Simulate network delay
        let data = Data()
        DispatchQueue.main.async {
            completion(data)  // Called much later!
        }
    }
}


// MARK: @escaping and self
/// # Explicit self Requirement
///
/// In @escaping closures, you must use `self` explicitly when accessing
/// instance properties or methods. This makes capture semantics clear.

class DataLoader {
    var data: Data?
    
    func load() {
        fetchData { [weak self] result in
            self?.data = result  // Must use self explicitly
        }
    }
}


// MARK: - @autoclosure - Lazy Evaluation
// ===========================================================================
/// # Automatic Closure Wrapping
///
/// @autoclosure automatically wraps an expression in a closure.
/// This enables lazy evaluation - the expression is only evaluated
/// when the closure is actually called.

/// Logs a message if condition is true.
///
/// Without @autoclosure, caller would need: log(true, message: { "Error" })
/// With @autoclosure, caller can use:      log(true, message: "Error")
///
/// - Parameters:
///   - condition: Whether to print the message.
///   - message: The message to print (lazily evaluated).
func log(condition: Bool, message: @autoclosure () -> String) {
    if condition {
        print(message())  // Only evaluated here if condition is true
    }
}

// Clean call site - looks like passing a String, but it's a closure!
log(condition: true, message: "Error occurred")

/// Demonstrates lazy evaluation with @autoclosure.
///
/// - Returns: A computed result (with side effect for demonstration).
func expensiveComputation() -> String {
    print("Computing...")  // This helps us see when it's called
    return "Result"
}

// Since condition is false, "Computing..." is NOT printed!
log(condition: false, message: expensiveComputation())

// Standard library uses @autoclosure:
// - assert(_:_:) - message only evaluated if assertion fails
// - precondition(_:_:)
// - ?? (nil coalescing) - right side only evaluated if left is nil
