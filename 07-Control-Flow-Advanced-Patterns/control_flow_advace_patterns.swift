//
//  control_flow_advace_patterns.swift
//
//  Created by Aakash Madhavlal Gupta on 01/12/25.
//
//  This file demonstrates Swift's advanced control flow features:
//  - Switch statement pattern matching
//  - Guard statement for early exit
//  - Labeled statements for nested loops
//  - Defer statement for cleanup
//

import Foundation


// MARK: - Switch Statement Power
// ===========================================================================
/// # Swift's Switch: Pattern Matching Excellence
///
/// Unlike C/Java, Swift's switch is a powerful pattern matching tool:
/// - No fall-through by default (no break needed)
/// - Must be exhaustive (cover all cases)
/// - Supports ranges, tuples, value binding, where clauses


// MARK: Basic Switch
/// Basic switch statement with string matching.
let grade = "A"
switch grade {
case "A":
    print("Excellent")
case "B":
    print("Good")
case "C":
    print("Fair")
default:
    print("Unknown")
}


// MARK: Multiple Values Per Case
/// You can match multiple values in a single case.
switch grade {
case "A", "B":
    print("Pass with distinction")
case "C", "D":
    print("Pass")
case "F":
    print("Fail")
default:
    print("Unknown")
}


// MARK: Range Matching
/// # Matching Against Ranges
///
/// Perfect for grading systems, age groups, or any numerical categorization.
let score = 85
switch score {
case 0..<60:
    print("Fail")
case 60..<70:
    print("D")
case 70..<80:
    print("C")
case 80..<90:
    print("B")
case 90...100:
    print("A")
default:
    print("Invalid")
}


// MARK: Tuple Matching
/// # Matching Tuples with Wildcards
///
/// The underscore (_) matches any value, making it perfect for
/// partial matching in tuples.
let point = (2, 0)
switch point {
case (0, 0):
    print("Origin")
case (_, 0):  // Any x, y = 0
    print("On x-axis")
case (0, _):  // x = 0, any y
    print("On y-axis")
case (-2...2, -2...2):
    print("Inside box")
default:
    print("Outside box")
}


// MARK: Value Binding
/// # Extracting Values in Switch Cases
///
/// Bind matched values to constants for use within the case.
switch point {
case (let x, 0):
    print("On x-axis at x = \(x)")
case (0, let y):
    print("On y-axis at y = \(y)")
case let (x, y):
    print("At (\(x), \(y))")
}


// MARK: Where Clause
/// # Adding Conditions to Cases
///
/// The where clause adds boolean conditions that must be true
/// for the case to match.
let anotherPoint = (1, -1)
switch anotherPoint {
case let (x, y) where x == y:
    print("On line x = y")
case let (x, y) where x == -y:
    print("On line x = -y")
case let (x, y):
    print("Arbitrary point (\(x), \(y))")
}


// MARK: Enum Matching with Associated Values
/// A network status enum demonstrating associated values.
enum NetworkStatus {
    case connected(speed: Int)
    case disconnected
    case connecting
}

let status = NetworkStatus.connected(speed: 100)

/// Pattern matching extracts associated values and applies conditions.
switch status {
case .connected(let speed) where speed > 50:
    print("Fast connection: \(speed) Mbps")
case .connected(let speed):
    print("Slow connection: \(speed) Mbps")
case .disconnected:
    print("No connection")
case .connecting:
    print("Connecting...")
}


// MARK: Fallthrough (Explicit)
/// # Explicit Fallthrough
///
/// Unlike C, Swift requires explicit fallthrough.
/// Without it, only the matching case executes.
let number = 5
switch number {
case 5:
    print("Five")
    fallthrough  // Continue to next case
case 6:
    print("Five or Six")
case 7:
    print("Five or Six or Seven")
default:
    break
}
// Prints: "Five" then "Five or Six"


// MARK: - Guard Statement
// ===========================================================================
/// # Guard: The Early Exit Pattern
///
/// Guard is the opposite of if - it requires the condition to be true
/// to continue. The else clause MUST exit the current scope.


// MARK: The Problem - Pyramid of Doom
/// This function shows deeply nested if-lets - hard to read!
///
/// - Parameters:
///   - name: Optional name
///   - age: Optional age
///   - email: Optional email
func processUserBad(name: String?, age: Int?, email: String?) {
    if let name = name {
        if let age = age {
            if let email = email {
                if age >= 18 {
                    if email.contains("@") {
                        print("Valid user: \(name), \(age), \(email)")
                    } else {
                        print("Invalid email")
                    }
                } else {
                    print("Too young")
                }
            } else {
                print("Missing email")
            }
        } else {
            print("Missing age")
        }
    } else {
        print("Missing name")
    }
}


// MARK: The Solution - Guard
/// Validates and processes user data using guard statements.
///
/// Guard provides:
/// 1. Unwrapped values available for REST of function
/// 2. Flat code structure (no pyramid nesting)
/// 3. Forced early exit - can't forget to return
/// 4. Clear validation at function start
///
/// - Parameters:
///   - name: Optional name - required
///   - age: Optional age - must be >= 0
///   - email: Optional email - must contain @
func processUser(name: String?, age: Int?, email: String?) {
    guard let name = name else {
        print("Name is missing")
        return
    }
    
    guard let age = age, age >= 0 else {
        print("Age is missing or invalid")
        return
    }
    
    guard let email = email, email.contains("@") else {
        print("Email is missing or invalid")
        return
    }
    
    // All values unwrapped and validated - no nesting!
    print("Valid user: \(name), \(age), \(email)")
}


// MARK: Guard in Loops
/// Using guard with continue for filtering in loops.
let numbers = [1, 2, nil, 4, nil, 6]

// Pattern matching in for loop
for case let number? in numbers {
    print(number)
}

// Or using guard
for number in numbers {
    guard let number = number else {
        continue
    }
    print(number)
}


// MARK: - Labeled Statements
// ===========================================================================
/// # Controlling Nested Loops
///
/// Labels let you specify which loop to break or continue
/// when you have nested loops.
outer: for i in 1...5 {
    for j in 1...5 {
        if j == 3 {
            continue outer  // Skip to next i
        }
        
        if i == 4 {
            break outer  // Exit both loops
        }
        
        print("\(i), \(j)")
    }
}


// MARK: - Defer Statement
// ===========================================================================
/// # Guaranteed Cleanup Code
///
/// Defer schedules code to run when the current scope exits,
/// regardless of how it exits (return, throw, break).

/// Demonstrates defer for cleanup.
///
/// Multiple defers execute in reverse order (LIFO).
///
/// - Parameter path: Path to process
func processFile(path: String) {
    // In real code: let file = openFile(path)
    
    defer {
        // closeFile(file)  // Always runs when function exits
        print("Cleanup: close file")
    }
    
    // Multiple defers run in reverse order (LIFO)
    defer { print("Third") }
    defer { print("Second") }
    defer { print("First") }
    
    // Process file...
    if true {
        return  // defer still runs!
    }
    
    // More processing...
}

processFile(path: "test.txt")
// Prints: First, Second, Third, Cleanup: close file

/*
 COMMON DEFER USE CASES:
 1. Closing files/connections
 2. Unlocking locks
 3. Cleanup resources
 4. Logging exit points
 5. Hiding loading indicators
*/
