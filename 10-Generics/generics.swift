//
//  generics.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 05/12/25.
//

// =============================================================================
// MARK: - GENERICS: FLEXIBLE, REUSABLE CODE
// =============================================================================
//
// Generics allow you to write flexible, reusable functions and types that can
// work with any type, subject to requirements you define.
//
// Key Concepts:
// - Type Parameters: Placeholder types like `T`, `Element`, `Key`
// - Type Constraints: Requirements types must meet (e.g., `T: Equatable`)
// - Where Clauses: Complex constraints on type relationships
// - Opaque Types: Hide concrete types while preserving type identity
//
// Benefits:
// - Avoid code duplication
// - Type-safe at compile time
// - No runtime overhead
//
// =============================================================================

// MARK: - The Problem: Type-Specific Functions

/// Swaps two integer values - works only for Int.
///
/// This demonstrates the problem without generics: you need a separate
/// function for each type you want to swap.
///
/// - Parameters:
///   - a: First integer (inout - will be modified).
///   - b: Second integer (inout - will be modified).
func swapInts(_ a: inout Int, _ b: inout Int) {
    let temp = a
    a = b
    b = temp
}

/// Swaps two string values - works only for String.
///
/// Another type-specific function - this doesn't scale!
///
/// - Parameters:
///   - a: First string (inout - will be modified).
///   - b: Second string (inout - will be modified).
func swapStrings(_ a: inout String, _ b: inout String) {
    let temp = a
    a = b
    b = a
}

// MARK: - The Solution: Generic Functions

/// Swaps two values of any type using generics.
///
/// The `<T>` declares a type parameter `T` that represents any type.
/// The compiler generates specialized versions for each type used.
///
/// ## Type Parameter
/// - `T`: A placeholder for any type.
///
/// ## Example
/// ```swift
/// var x = 1, y = 2
/// swap(&x, &y)  // Works with Int
///
/// var s1 = "hello", s2 = "world"
/// swap(&s1, &s2)  // Works with String
/// ```
///
/// - Parameters:
///   - a: First value (inout - will be modified).
///   - b: Second value (inout - will be modified).
func swap<T>(_ a: inout T, _ b: inout T) {
    let temp = a
    a = b
    b = temp
}

var x = 1, y = 2
swap(&x, &y)  // Works with Int

var s1 = "hello", s2 = "world"
swap(&s1, &s2) // Works with String


// MARK: - Generic Types

/// A generic first-in-first-out (FIFO) queue.
///
/// Works with any element type. The type is specified when creating an instance.
///
/// ## Type Parameter
/// - `Element`: The type of items stored in the queue.
///
/// ## Usage
/// ```swift
/// var intQueue = Queue<Int>()
/// intQueue.enqueue(1)
/// intQueue.enqueue(2)
/// let first = intQueue.dequeue()  // Optional(1)
///
/// var stringQueue = Queue<String>()
/// stringQueue.enqueue("Hello")
/// ```
///
/// ## Complexity
/// - `enqueue`: O(1) amortized
/// - `dequeue`: O(n) - could be optimized with circular buffer
struct Queue<Element> {
    private var elements: [Element] = []
    
    /// Whether the queue has no elements.
    var isEmpty: Bool { elements.isEmpty }
    
    /// The number of elements in the queue.
    var count: Int { elements.count }
    
    /// The first element without removing it, or nil if empty.
    var front: Element? { elements.first }
    
    /// Adds an element to the back of the queue.
    /// - Parameter element: The element to add.
    mutating func enqueue(_ element: Element) {
        elements.append(element)
    }
    
    /// Removes and returns the first element, or nil if empty.
    /// - Returns: The first element, or nil if the queue is empty.
    mutating func dequeue() -> Element? {
        return isEmpty ? nil : elements.removeFirst()
    }
}

var intQueue = Queue<Int>()
intQueue.enqueue(1)
intQueue.enqueue(2)
intQueue.enqueue(3)
intQueue.enqueue(4)
print(intQueue.dequeue() as Any)


var stringQueue = Queue<String>()
stringQueue.enqueue("Hello")


// MARK: - Type Constraints

/// Finds the index of a value in an array.
///
/// Uses a type constraint `T: Equatable` to require that the type
/// can be compared for equality. Without this, we couldn't use `==`.
///
/// ## Type Constraint
/// - `T: Equatable`: The type must support equality comparison.
///
/// ## Example
/// ```swift
/// findIndex(of: 3, in: [1, 2, 3, 4])     // Optional(2)
/// findIndex(of: "b", in: ["a", "b", "c"]) // Optional(1)
/// ```
///
/// - Parameters:
///   - value: The value to search for.
///   - items: The array to search in.
/// - Returns: The index of the first match, or nil if not found.
func findIndex<T: Equatable>(of value: T, in items: [T]) -> Int? {
    for (index, item) in items.enumerated() {
        if item == value {
            return index
        }
    }
    
    return nil
}

print(findIndex(of: 3, in: [1, 2, 3, 4]) as Any) // Optional(2)
print(findIndex(of: "b", in: ["a", "b", "c"]) as Any)  // Optional(1)

/// Processes a value that is both comparable and string-convertible.
///
/// Demonstrates multiple type constraints using `&`.
///
/// ## Type Constraints
/// - `T: Comparable`: Can be compared with `<`, `>`, etc.
/// - `T: CustomStringConvertible`: Has a `description` property.
///
/// - Parameter value: A value meeting both constraints.
func process<T: Comparable & CustomStringConvertible>(_ value: T) {
    print(value.description)
}


// MARK: - Where Clauses for Complex Constraints

/// A protocol representing a container with indexed access.
protocol Container {
    associatedtype Item
    var count: Int { get }
    subscript(_ index: Int) -> Item { get }
}

/// Checks if all items in two containers match.
///
/// Uses a `where` clause for complex constraints that can't be expressed inline.
///
/// ## Where Clause Constraints
/// - `C1.Item == C2.Item`: Both containers hold the same type.
/// - `C1.Item: Equatable`: Items can be compared for equality.
///
/// ## Example
/// ```swift
/// let array1 = [1, 2, 3]
/// let array2 = [1, 2, 3]
/// allItemsMatch(array1, array2)  // true
/// ```
///
/// - Parameters:
///   - container1: First container.
///   - container2: Second container.
/// - Returns: True if both containers have identical items in order.
func allItemsMatch<C1: Container, C2: Container>(
    _ container1: C1, _ container2: C2
) -> Bool where C1.Item == C2.Item, C1.Item: Equatable {
    guard container1.count == container2.count else {
        return false
    }
    
    for index in 0..<container1.count {
        if container1[index] != container2[index] {
            return false
        }
    }
    
    return true
}


// MARK: - Generic Extensions

/// Extension adding a `middle` property to any Queue.
extension Queue {
    /// Returns the middle element, or nil if empty.
    var middle: Element? {
        guard !isEmpty else { return nil }
        return elements[count / 2]
    }
}
print("\(intQueue.middle as Any)")

/// Extension adding `sum()` to Queue when Element is Numeric.
///
/// This is a constrained extension - the method only exists when
/// the Element type conforms to Numeric.
///
/// ## Constraint
/// - `Element: Numeric`: Only available for numeric element types.
extension Queue where Element: Numeric {
    /// Calculates the sum of all elements in the queue.
    /// - Returns: The sum of all elements.
    func sum() -> Element {
        elements.reduce(0, +)
    }
}

print("\(intQueue.sum())")


// MARK: - Opaque Types (some)

/// A protocol for drawable shapes.
protocol Shape {
    /// Returns a string representation of the shape.
    func draw() -> String
}

/// A square shape.
struct Square: Shape {
    func draw() -> String { "□" }
}

/// A triangle shape.
struct Triangle: Shape {
    func draw() -> String { "△" }
}

/// Returns a Shape (protocol return type).
///
/// This uses a protocol as return type, which has limitations:
/// - Can't use with Self requirements
/// - Type information is erased
///
/// - Returns: A shape instance.
func makeShape() -> Shape { return Square() }

/// Returns an opaque Shape type using `some`.
///
/// The `some` keyword creates an opaque return type:
/// - Caller doesn't know the concrete type
/// - Compiler knows the exact type (type identity preserved)
/// - Works with protocols that have associated types or Self requirements
///
/// ## Benefits of Opaque Types
/// - Hides implementation details
/// - Preserves type information for compiler optimizations
/// - Required for SwiftUI view builders
///
/// - Returns: Some specific Shape (compiler knows it's Triangle).
func makeSomeShape() -> some Shape { Triangle() }

let s = makeShape()
print(s.draw())  // "□"

let s3 = makeSomeShape()
print(s3.draw())  // "△"
