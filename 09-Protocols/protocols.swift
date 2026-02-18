//
//  protocols.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 03/12/25.
//

// =============================================================================
// MARK: - PROTOCOLS: BLUEPRINTS FOR TYPES
// =============================================================================
//
// Protocols define a blueprint of methods, properties, and other requirements.
// They are the foundation of Swift's Protocol-Oriented Programming paradigm.
//
// Key Concepts:
// - Protocols define WHAT a type must do, not HOW
// - Any type (struct, class, enum) can conform to protocols
// - A type can conform to multiple protocols
// - Protocols enable polymorphism and loose coupling
//
// =============================================================================

/*
 # Swift Protocol Discussion Summary

 ## Why `{ get }` vs `{ get set }` Matters

 Swift protocols define *capabilities*, not storage. The keywords specify what conforming types must expose:

 - `get` → property must be readable.
 - `get set` → property must be readable AND writable.

 Protocols do **not** enforce immutability; they only enforce what is available through the protocol interface.

 ---

 ## Why You Could Mutate `id` Even Though Protocol Says `{ get }`

 ### Protocol:
 ```swift
 protocol Identifiable {
     var id: String { get }
 }
 ```

 This means *minimum requirement*: it must be readable.
 It **does not forbid** having a setter.

 ### Your struct:
 ```swift
 struct User: Identifiable {
     var id: String
     var name: String
 }
 ```

 Since `id` is declared as `var`, it is writable.
 Therefore:

 ```swift
 var user = User(id: "1", name: "Aakash")
 user.id = "2"   // Allowed
 ```

 This is legal because you're accessing the **concrete type**, not the protocol view.

 ---

 ## Protocol View vs Concrete View

 ### Concrete type (`User`)
 Writable if declared as `var`.

 ### Protocol view (`Identifiable`)
 Setter is hidden because protocol only requires `get`.

 Example:
 ```swift
 let identifiable: Identifiable = user
 identifiable.id = "2"   // ❌ Not allowed
 ```

 ---

 ## Is Using `var id` Instead of `let id` Incorrect?

 ❌ No — it is still a **valid implementation**.

 Protocol requires only:
 ```swift
 var id: String { get }
 ```

 Your type is allowed to give *more capability* (a setter).
 However, it might be a **design mistake** if you intended immutability.

 ---

 ## How to Actually Prevent Mutation

 ### 1. Use `let`:
 ```swift
 struct User: Identifiable {
     let id: String
 }
 ```

 ### 2. Use `private(set)`:
 ```swift
 struct User: Identifiable {
     private(set) var id: String
 }
 ```

 ### 3. Use protocol typing externally:
 ```swift
 func process(_ user: Identifiable) { /* read-only */ }
 ```

 ---

 ## Key Takeaways

 - Protocol `{ get }` does not mean immutable.
 - Concrete types can always provide **more** capability than required.
 - Mutability depends on the **type you use to access** (`User` vs `Identifiable`).
 - To enforce true read-only behavior, you must enforce it in the concrete type (`let`, `private(set)`).

 ---

 ## Example Summary Code

 ```swift
 protocol Identifiable {
     var id: String { get }
 }

 protocol Nameable {
     var name: String { get set }
 }

 struct User: Identifiable, Nameable {
     let id: String       // Immutable
     var name: String
 }

 var user = User(id: "1", name: "Aakash")
 user.name = "Gupta"     // Allowed
 user.id = "2"           // ❌ Not allowed
 ```

 */

// MARK: - Basic Protocol with Properties

/// A protocol that requires a read-only identifier property.
///
/// Types conforming to `Identifiable` must provide a string-based unique identifier.
/// The `{ get }` requirement means the property must be readable, but conforming
/// types may also make it writable.
///
/// ## Example
/// ```swift
/// struct User: Identifiable {
///     let id: String  // Satisfies { get } with immutable property
/// }
/// ```
///
/// - Important: `{ get }` is a MINIMUM requirement, not an immutability constraint.
protocol Identifiable {
    var id: String { get } // Read-only requirement
}

/// A protocol that requires a read-write name property.
///
/// Types conforming to `Nameable` must provide a mutable name property.
/// The `{ get set }` requirement means the property must be both readable AND writable.
///
/// ## Example
/// ```swift
/// struct Person: Nameable {
///     var name: String  // Must be var, not let
/// }
/// ```
protocol Nameable {
    var name: String { get set } // Read-write requirement
}

/// A user type that conforms to both `Identifiable` and `Nameable` protocols.
///
/// Demonstrates how a single type can satisfy multiple protocol requirements.
/// - `id` is immutable (uses `let`) - provides more restriction than required
/// - `name` is mutable (uses `var`) - matches the `{ get set }` requirement
///
/// ## Usage
/// ```swift
/// var user = User(id: "123", name: "Aakash")
/// user.name = "Updated Name"  // ✅ Allowed
/// // user.id = "456"          // ❌ Compile error - id is let
/// ```
struct User: Identifiable, Nameable {
    let id: String
    var name: String
}

var user = User(id: "1", name: "Aakash")


// MARK: - Protocol with Methods

/// A protocol for types that can draw themselves.
///
/// Defines the drawing contract that conforming types must implement.
/// Used for polymorphic rendering of different shapes.
///
/// ## Methods
/// - `draw()`: Renders the shape to output
/// - `resize(scale:)`: Adjusts the shape size by a factor
protocol Drawable {
    /// Renders the shape to the console or graphics context.
    func draw()
    
    /// Resizes the shape by a scale factor.
    /// - Parameter scale: The multiplier for the current size.
    func resize(scale: Double)
}

/// A circle shape that conforms to `Drawable`.
///
/// Demonstrates implementing protocol methods in a struct.
///
/// - Note: The `resize` method cannot mutate properties because
///   it's declared as non-mutating in the protocol.
struct Circle: Drawable {
    var radius: Double
    
    /// Draws the circle by printing its description.
    func draw() {
        print("Drawing circle with radius \(radius)")
    }
    
    /// Placeholder for resize - cannot mutate in non-mutating method.
    func resize(scale: Double) {
        // Can't mutate in non-mutating method
    }
}


// MARK: - Mutating Protocol Methods

/// A protocol for types that can be resized.
///
/// Uses the `mutating` keyword to allow value types (structs, enums)
/// to modify their properties when implementing this method.
///
/// ## When to Use `mutating`
/// - Required when protocol methods need to modify value type properties
/// - Classes don't need `mutating` keyword (they're reference types)
///
/// ## Example
/// ```swift
/// struct Box: Resizable {
///     var size: Double = 10
///     mutating func resize(by factor: Double) {
///         size *= factor
///     }
/// }
/// ```
protocol Resizable {
    /// Resizes the type by multiplying its dimensions by the given factor.
    /// - Parameter factor: The multiplier for current dimensions.
    mutating func resize(by factor: Double)
}

/// A square shape that can be resized.
///
/// Demonstrates the `mutating` keyword for protocol conformance
/// in value types.
struct Square: Resizable {
    var side: Double
    
    /// Resizes the square by multiplying its side length.
    /// - Parameter factor: The scale factor to apply.
    mutating func resize(by factor: Double) {
        side = side * factor
    }
}

var square = Square(side: 10)
square.resize(by: 2)
print(square.side)


// MARK: - Protocol Extensions (Default Implementations)

/// A protocol for types that can generate greetings.
///
/// Demonstrates protocol extensions for providing default implementations.
/// Conforming types get `greet()` and `formalGreet()` for free,
/// but can override them if needed.
protocol Greetable {
    var name: String { get }
    
    /// Returns a greeting message.
    func greet() -> String
}

/// Default implementations for `Greetable`.
///
/// Protocol extensions allow you to provide default behavior
/// that conforming types automatically inherit.
extension Greetable {
    /// Default greeting implementation.
    /// - Returns: A casual greeting with the name.
    func greet() -> String {
        return "Hello, \(name)!"
    }
    
    /// Returns a formal greeting.
    /// - Returns: A formal salutation with the name.
    func formalGreet() -> String {
        return "Dear \(name), greetings."
    }
}

/// A person that uses default `Greetable` implementations.
///
/// Gets `greet()` and `formalGreet()` automatically from the protocol extension.
struct Person: Greetable {
    let name: String
    // greet() and formalGreet() automatically available
}

let person = Person(name: "Aakash")
print(person.greet())
print(person.formalGreet())


/// A robot that overrides the default `greet()` implementation.
///
/// Demonstrates that conforming types can provide custom implementations
/// to override protocol extension defaults.
struct Robot: Greetable {
    let name: String
    
    /// Custom robotic greeting.
    /// - Returns: A robot-style greeting.
    func greet() -> String {
        return "BEEP BOOP, I AM \(name)"
    }
}

let robot = Robot(name: "Aakash")
print(robot.greet())


// MARK: - Protocol Inheritance

/// A protocol requiring a name property.
protocol Name {
    var name: String { get }
}

/// A protocol requiring an age property.
protocol Aged {
    var age: Int { get }
}

/// A protocol that inherits from both `Name` and `Aged`.
///
/// Protocol inheritance creates a hierarchy where conforming types
/// must satisfy ALL requirements from the parent protocols plus any new ones.
///
/// ## Inheritance Chain
/// `Person_2` requires: `name` (from Name) + `age` (from Aged) + `email` (own)
protocol Person_2: Name, Aged {
    var email: String { get }
}

/// An employee type that conforms to the composite `Person_2` protocol.
///
/// Must provide all three properties: `name`, `age`, and `email`.
struct Employee: Person_2 {
    var name: String
    var age: Int
    var email: String
}


// MARK: - Protocol Composition

/// A protocol for types that can fly.
protocol Flyable {
    /// Performs flying action.
    func fly()
}

/// A protocol for types that can swim.
protocol Swimmable {
    /// Performs swimming action.
    func swim()
}

/// Demonstrates protocol composition using `&` operator.
///
/// Accepts any type that conforms to BOTH `Flyable` AND `Swimmable`.
/// This is useful when you need a type with multiple capabilities
/// without creating a new protocol.
///
/// - Parameter vehicle: A type conforming to both Flyable and Swimmable.
func amphibiousVehcicle(_ vehicle: Flyable & Swimmable) {
    vehicle.fly()
    vehicle.swim()
}

/// A seaplane that can both fly and swim.
///
/// Demonstrates conforming to multiple protocols for protocol composition.
struct SeaPlane: Flyable & Swimmable {
    func fly() { print("Flying") }
    func swim() { print("Swimming") }
}

amphibiousVehcicle(SeaPlane())


// MARK: - Protocol as Type

/// A protocol representing any animal that can make sounds.
///
/// Used to demonstrate protocols as types, enabling heterogeneous collections.
protocol Animal {
    /// Makes the characteristic sound of the animal.
    func makeSound()
}

/// A dog that barks.
struct Dog: Animal {
    func makeSound() {
        print("Woof")
    }
}

/// A cat that meows.
struct Cat: Animal {
    func makeSound() {
        print("Meow")
    }
}

// Protocol as array element type - heterogeneous collection
let animals: [Animal] = [Dog(), Cat()]
animals.forEach { $0.makeSound() }

/// Plays a sound from any animal.
///
/// Demonstrates using a protocol as a parameter type,
/// enabling polymorphic behavior.
///
/// - Parameter animal: Any type conforming to `Animal`.
func makePlaySound(_ animal: Animal) {
    animal.makeSound()
}


// MARK: - Associated Types with Constraints

/// A protocol for containers whose items can be summed.
///
/// Uses an associated type with a `Numeric` constraint to ensure
/// the items can participate in arithmetic operations.
///
/// ## Associated Type
/// `Item` must conform to `Numeric`, enabling the `sum()` method.
///
/// ## Example
/// ```swift
/// struct IntBox: SummableContainer {
///     var items: [Int]  // Int conforms to Numeric
/// }
/// let box = IntBox(items: [1, 2, 3])
/// print(box.sum())  // 6
/// ```
protocol SummableContainer {
    associatedtype Item: Numeric
    var items: [Item] { get }
}

/// Default implementation for summing container items.
extension SummableContainer {
    /// Calculates the sum of all items in the container.
    /// - Returns: The total sum of all items.
    func sum() -> Item {
        items.reduce(0, +)
    }
}

/// A box containing integers that can be summed.
struct NumberBox: SummableContainer {
    var items: [Int]
}

let box = NumberBox(items: [1, 2, 3, 4, 5])
print(box.sum())
