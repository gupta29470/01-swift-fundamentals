//
//  memory_management_arc.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 05/12/25.
//

// =============================================================================
// MARK: - MEMORY MANAGEMENT WITH ARC
// =============================================================================
//
// ARC = Automatic Reference Counting
// Swift automatically manages memory for reference types (classes).
// However, you need to understand it to avoid memory leaks.
//
// Key Concepts:
// - Reference Count: Number of strong references to an object
// - Strong Reference: Default, increases reference count
// - Weak Reference: Doesn't increase count, becomes nil when object deallocates
// - Unowned Reference: Doesn't increase count, assumed always valid
// - Reference Cycle: Two objects holding strong references to each other
//
// Important:
// - ARC only applies to CLASSES (reference types)
// - Structs and enums are value types - no reference counting needed
//
// =============================================================================

// MARK: - How ARC Works

/// A simple person class demonstrating ARC lifecycle.
///
/// The `init` and `deinit` print messages help visualize when objects
/// are created and destroyed.
///
/// ## Reference Counting
/// - Each strong reference increases the count
/// - When count reaches 0, `deinit` is called
/// - Memory is freed after `deinit` completes
class Person {
    let name: String
    var apartment: Apartment_2?  // Strong reference to apartment
    
    init(name: String) {
        self.name = name
        print("\(name) is being initialized")
    }
    
    /// Called when the object is about to be deallocated.
    ///
    /// Use `deinit` for cleanup: close files, remove observers, etc.
    deinit {
        print("\(name) is being deinitialized")
    }
}

// MARK: Demonstrating Reference Counting

/// Shows how reference count changes with assignments.
func demonstrateReferenceCounting() {
    var reference1: Person? = Person(name: "Aakash") // Count: 1
    var reference2 = reference1 // Count: 2
    var reference3 = reference1 // Count: 3

    reference1 = nil  // Count: 2
    reference2 = nil  // Count: 1
    reference3 = nil  // Count: 0 → deinit called
}


// MARK: - Strong Reference Cycles (Memory Leaks)

/// An apartment with a STRONG reference to its tenant.
///
/// ⚠️ This creates a reference cycle with Person:
/// - Person holds strong reference to Apartment
/// - Apartment holds strong reference to Person
/// - Neither can be deallocated!
///
/// This is the WRONG approach - shown for educational purposes.
class Apartment {
    let unit: String
    var tenant: Person? // Strong reference - CAUSES LEAK!
    
    init(unit: String) {
        self.unit = unit
    }
    
    deinit { print("Apartment \(unit) deinitialized") }
}

/// Demonstrates a memory leak from a reference cycle.
///
/// After setting both to nil, neither object is deallocated
/// because they still reference each other.
func demonstrateMemoryLeak() {
    var john: Person? = Person(name: "John")
    var unit4A: Apartment? = Apartment(unit: "4A")
    
    // Create cycle
    john?.apartment = unit4A as? Apartment_2
    unit4A?.tenant = john
    
    // Memory leak! Neither can be deallocated
    john = nil      // Person still held by Apartment
    unit4A = nil    // Apartment still held by Person
    // No deinit messages printed!
}


// MARK: - Breaking Cycles with weak

/// An apartment with a WEAK reference to its tenant.
///
/// Using `weak` breaks the reference cycle:
/// - Person holds strong reference to Apartment
/// - Apartment holds WEAK reference to Person
/// - When Person's count hits 0, it deallocates
/// - Apartment.tenant automatically becomes nil
///
/// ## Rules for `weak`
/// - Must be `var` (can become nil)
/// - Must be Optional (nil when object deallocates)
/// - Use when the reference might outlive the referenced object
class Apartment_2 {
    let unit: String
    
    /// Weak reference - doesn't increase reference count.
    /// Automatically becomes nil when Person is deallocated.
    weak var tenant: Person?
    
    init(unit: String) { self.unit = unit }
    
    deinit { print("Apartment \(unit) deinitialized") }
}

/// Demonstrates proper memory management with weak references.
func demonstrateWeakReference() {
    var john: Person? = Person(name: "John")
    var unit4A: Apartment_2? = Apartment_2(unit: "4A")
    
    john?.apartment = unit4A
    unit4A?.tenant = john
    
    john = nil
    // Person count: 0 → deinitialized
    // Apartment.tenant automatically becomes nil
    
    unit4A = nil
    // Apartment count: 0 → deinitialized
}


// MARK: - unowned References

/// A customer who can have a credit card.
///
/// Customer has a strong reference to their card.
/// The relationship is: Customer can exist without Card,
/// but Card cannot exist without Customer.
class Customer {
    let name: String
    var card: CreditCard?
    
    init(name: String) { self.name = name }
    deinit { print("\(name) deinitialized") }
}

/// A credit card with an unowned reference to its customer.
///
/// Uses `unowned` because:
/// - Card cannot exist without Customer
/// - Card's lifetime is always <= Customer's lifetime
/// - No need for optional (we know it's always valid)
///
/// ## Rules for `unowned`
/// - Not optional (assumes always valid)
/// - Use when reference will NEVER be nil during its lifetime
/// - Accessing after object deallocates = CRASH
///
/// ## When to Use
/// - Child objects that can't exist without parent
/// - Closures that capture `self` when self outlives the closure
class CreditCard {
    let number: String
    
    /// Unowned reference - always valid, not optional.
    unowned let customer: Customer
    
    init(number: String, customer: Customer) {
        self.number = number
        self.customer = customer
    }
    
    deinit { print("Card \(number) deinitialized") }
}

/// Demonstrates unowned references with proper lifetimes.
func demonstrateUnownedReference() {
    var john: Customer? = Customer(name: "John")
    john?.card = CreditCard(number: "1234-5678", customer: john!)
    
    john = nil
    // Both Customer and CreditCard deinitialized
    // CreditCard can't exist without Customer, so unowned is safe
}


// MARK: - Summary: weak vs unowned

/*
 ┌─────────────────────────────────────────────────────────────────────────┐
 │                        weak vs unowned Reference                        │
 ├─────────────────┬─────────────────────────┬─────────────────────────────┤
 │   Attribute     │         weak            │         unowned             │
 ├─────────────────┼─────────────────────────┼─────────────────────────────┤
 │ Optional?       │ Yes (always optional)   │ No (non-optional)           │
 │ Becomes nil?    │ Yes, automatically      │ No (crashes if accessed)    │
 │ Use when        │ Reference might outlive │ Reference never outlives    │
 │                 │ the referenced object   │ the referenced object       │
 │ Common use      │ Delegates, parent refs  │ Child objects, closures     │
 │ Syntax          │ weak var delegate       │ unowned let owner           │
 └─────────────────┴─────────────────────────┴─────────────────────────────┘
 
 GOLDEN RULE:
 - Use `weak` when in doubt (safer)
 - Use `unowned` only when you're 100% sure the reference outlives the owner
 */
