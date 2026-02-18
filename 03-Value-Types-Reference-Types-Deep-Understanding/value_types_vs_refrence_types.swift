//
//  value_types_vs_refrence_types.swift
//
//  Created by Aakash Madhavlal Gupta on 27/11/25.
//
//  This file demonstrates the fundamental difference between value types
//  and reference types in Swift:
//  - Struct vs Class behavior
//  - Copy-on-Write optimization
//  - Mutating methods
//  - Identity vs Equality
//  - When to use which
//

import SwiftUI


// MARK: - Value Types (Structs, Enums, Tuples)
// ===========================================================================
/// # Value Types: Copied, Not Shared
///
/// When you assign a value type to a new variable, a complete COPY is made.
/// Each copy is independent - modifying one doesn't affect the other.
///
/// ## Real-World Analogy:
/// Think of photocopying a document. After copying, you have two independent
/// documents. Writing on one doesn't change the other.
///
/// ## Memory Behavior:
/// ```
/// Stack:
/// ┌─────────┐     ┌─────────┐
/// │ p1      │     │ p2      │  ← Completely separate copies
/// │ x: 1    │     │ x: 3    │
/// │ y: 2    │     │ y: 2    │
/// └─────────┘     └─────────┘
/// ```

/// A 2D point demonstrating value type behavior.
///
/// Points are perfect value types because:
/// - They encapsulate simple data
/// - Two points with the same coordinates should be considered equal
/// - Copying a point should give you an independent copy
///
/// ## Example:
/// ```swift
/// var p1 = Point(x: 0, y: 0)
/// var p2 = p1       // p2 is a COPY
/// p2.x = 10         // Only p2 changes
/// print(p1.x)       // Still 0!
/// ```
struct Point {
    /// The x-coordinate of the point.
    var x: Int
    /// The y-coordinate of the point.
    var y: Int
}

// Demonstrating value type copy behavior
var p1 = Point(x: 1, y: 2)
var p2 = p1  // COPY created - completely independent

p2.x = 3
print(p1.x)  // 1 - p1 is unchanged!
print(p2.x)  // 3 - only p2 was modified

// Memory visualization:
// p1: [x: 1, y: 2] at address 0x1000
// p2: [x: 3, y: 2] at address 0x2000 (different location)


// MARK: - Copy-on-Write (COW) Optimization
// ===========================================================================
/// # Copy-on-Write: Smart Lazy Copying
///
/// Swift collections (Array, Dictionary, Set, String) use Copy-on-Write.
/// This means the actual data isn't copied until one copy is modified.
///
/// ## Why This Matters:
/// Without COW, passing a large array to a function would copy all elements.
/// With COW, only a reference is copied until modification is needed.
///
/// ## Visual Representation:
/// ```
/// Before modification:
/// array1 ──┐
///          ├──► [1, 2, 3, 4, 5]  ← Shared storage
/// array2 ──┘
///
/// After array2.append(6):
/// array1 ─────► [1, 2, 3, 4, 5]      ← Original
/// array2 ─────► [1, 2, 3, 4, 5, 6]   ← New copy
/// ```

var array1: [Int] = [1, 2, 3, 4, 5]
var array2 = array1  // No copy yet! Both point to same storage

// Only when one is modified does the copy happen:
array2.append(6)  // NOW a copy is made

print(array1)  // [1, 2, 3, 4, 5] - unchanged
print(array2)  // [1, 2, 3, 4, 5, 6] - modified copy

// This is why large arrays aren't slow to "copy"
// Swift collections (Array, Dictionary, Set, String) all use COW


// MARK: - Mutating Methods in Structs
// ===========================================================================
/// # Mutating Methods: Modifying Value Type Internals
///
/// Because struct methods receive a copy of `self`, they can't modify
/// properties by default. The `mutating` keyword allows modifications.
///
/// ## How It Works:
/// - Regular methods: Receive read-only copy of self
/// - Mutating methods: Receive self as `inout`, changes written back
///
/// ## Key Implications:
/// - Can't call mutating methods on `let` instances
/// - `mutating` can even replace the entire `self`

/// A counter demonstrating mutating methods in structs.
///
/// Without `mutating`, the increment() method couldn't modify count
/// because methods on value types receive a copy of self.
struct Counter {
    /// The current count value.
    var count = 0
    
    /// Increments the counter by 1 and returns the new value.
    ///
    /// Must be marked `mutating` because it modifies `self.count`.
    /// Cannot be called on instances declared with `let`.
    ///
    /// - Returns: The new count value after incrementing.
    mutating func increment() -> Int {
        count += 1
        return count
    }
    
    /// Resets the counter to its initial state.
    ///
    /// Demonstrates that mutating methods can even replace the entire
    /// value of `self` with a new instance.
    mutating func reset() {
        self = Counter()  // Can even replace entire self!
    }
}

var counter = Counter()
print(counter.increment())  // 1
print(counter.increment())  // 2
print(counter.increment())  // 3
counter.reset()
print(counter.count)        // 0

// This doesn't work with 'let':
let fixedCounter = Counter()
// fixedCounter.increment()  // ❌ Error! Can't call mutating on let


// MARK: - Reference Types (Classes)
// ===========================================================================
/// # Reference Types: Shared, Not Copied
///
/// When you assign a reference type to a new variable, both variables
/// point to the SAME object in memory. Changes through either variable
/// affect the same underlying data.
///
/// ## Real-World Analogy:
/// Think of a shared Google Doc. Everyone has the same link (reference),
/// and changes by anyone are visible to everyone.
///
/// ## Memory Behavior:
/// ```
/// Stack:           Heap:
/// ┌─────────┐     ┌────────────────┐
/// │ person1 ├────►│ Person object  │
/// └─────────┘     │ name: "John"   │◄─── Both point here!
/// ┌─────────┐     └────────────────┘
/// │ person2 ├────────────┘
/// └─────────┘
/// ```

/// A person class demonstrating reference type behavior.
///
/// When you assign one Person variable to another, both reference
/// the SAME object. Modifying through either variable affects both.
///
/// ## Example:
/// ```swift
/// let p1 = Person(name: "Aakash", age: 26)
/// let p2 = p1           // Same reference!
/// p2.name = "John"      // Both see this change
/// print(p1.name)        // "John" - changed!
/// ```
class Person {
    /// The person's name.
    var name: String
    /// The person's age.
    var age: Int
    
    /// Creates a new Person with the specified name and age.
    /// - Parameters:
    ///   - name: The person's name.
    ///   - age: The person's age.
    init(name: String, age: Int) {
        self.name = name
        self.age = age
    }
}

let person1 = Person(name: "Aakash", age: 26)
let person2 = person1  // Same reference, NOT a copy

person2.name = "John"

print(person1.name)  // "John" (both changed!)
print(person2.name)  // "John"


// MARK: - Identity Check (===)
/// # Identity vs Equality
///
/// - `==` checks if two values are EQUAL (same content)
/// - `===` checks if two references point to the SAME object (identity)
///
/// This distinction only applies to reference types.

// Are they the same instance?
print(person1 === person2)  // true (same object in memory)

let person3 = Person(name: "John", age: 28)
print(person1 === person3)  // false (different objects, even if equal values)


// MARK: - Inheritance (Class Only)
// ===========================================================================
/// # Inheritance: Classes Only
///
/// Only classes support inheritance. Structs and enums cannot inherit
/// from other types (though they can conform to protocols).
///
/// ## Key Points:
/// - Use `super.init()` to call parent initializer
/// - Use `override` to replace parent methods
/// - Methods are dynamically dispatched (virtual)

/// A base vehicle class demonstrating inheritance.
class Vehicle {
    /// The number of wheels on this vehicle.
    var wheels: Int
    
    /// Creates a vehicle with the specified number of wheels.
    /// - Parameter wheels: Number of wheels.
    init(wheels: Int) {
        self.wheels = wheels
    }
    
    /// Returns a description of this vehicle.
    /// Subclasses can override this to provide custom descriptions.
    /// - Returns: A string describing the vehicle.
    func describe() -> String {
        return "Vehicle with \(wheels) wheels"
    }
}

/// A car is a specialized vehicle with a brand.
///
/// Demonstrates:
/// - Calling `super.init()` from subclass
/// - Overriding parent methods
/// - Adding new properties
class Car: Vehicle {
    /// The car's brand/manufacturer.
    var brand: String
    
    /// Creates a car with the specified brand.
    /// Cars always have 4 wheels.
    /// - Parameter brand: The car manufacturer.
    init(brand: String) {
        self.brand = brand
        super.init(wheels: 4)  // Call parent initializer
    }
    
    /// Overrides the parent's describe method.
    override func describe() -> String {
        return "\(brand) car with \(wheels) wheels"
    }
}

/// A motorcycle is a 2-wheeled vehicle.
class Motorcycle: Vehicle {
    /// Creates a motorcycle (always 2 wheels).
    init() {
        super.init(wheels: 2)
    }
}

let car = Car(brand: "Tesla")
let bike = Motorcycle()

print(car.describe())   // "Tesla car with 4 wheels"
print(bike.describe())  // "Vehicle with 2 wheels" (uses parent implementation)


// MARK: - When to Use Which - Decision Framework
// ===========================================================================
/// # Decision Guide: Struct vs Class
///
/// ## Use STRUCT when:
/// 1. Primary purpose is encapsulating data
/// 2. Properties are also value types
/// 3. No need for inheritance
/// 4. No need for shared mutable state
/// 5. Identity doesn't matter (two Points with same x,y are equal)
///
/// ## Use CLASS when:
/// 1. Need inheritance
/// 2. Need shared mutable state
/// 3. Identity matters (this specific instance)
/// 4. Working with Objective-C APIs
/// 5. Need deinitializer for cleanup

// MARK: Good Struct Examples
/// A user model - perfect as a struct.
///
/// Users are data containers where identity comes from the `id`,
/// not from being a specific instance in memory.
struct User {
    let id: UUID
    var name: String
    var email: String
}

/// A rectangle - pure geometry, perfect value type.
struct Rectangle {
    var width: Double
    var height: Double
    
    /// Computed property - derived from stored properties.
    var area: Double { width * height }
}


// MARK: Good Class Examples
/// A network manager singleton - needs shared mutable state.
///
/// This is a class because:
/// 1. It's a singleton (shared instance)
/// 2. It has mutable state (cache)
/// 3. Identity matters (there's only one)
class NetworkManager {
    /// The shared singleton instance.
    static let shared = NetworkManager()
    
    /// Private init prevents creating other instances.
    private init() {}
    
    /// Response cache - shared mutable state.
    var cache: [String: Data] = [:]
    
    /// Fetches data from a URL.
    /// - Parameter url: The URL to fetch from.
    /// - Returns: The fetched data, or nil if not available.
    func fetch(url: String) async -> Data? {
        // Shared instance, shared cache
        return nil
    }
}


// MARK: - SwiftUI Specific Patterns
// ===========================================================================
// SwiftUI Rule: Almost Always Struct
//
// Views are structs because:
// - Lightweight and cheap to recreate
// - Value semantics for predictable data flow
// - No reference counting overhead
//
// Data models are often structs:
// struct Note: Identifiable {
//     let id: UUID
//     var title: String
//     var content: String
// }
//
// Observable classes for shared state:
// @Observable
// class NoteStore {
//     var notes: [Note] = []
// }
