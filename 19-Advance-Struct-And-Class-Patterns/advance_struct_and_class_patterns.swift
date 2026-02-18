//
//  advance_struct_and_class_patterns.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 15/01/26.
//

import Foundation

// =============================================================================
// MARK: - ADVANCED STRUCT AND CLASS PATTERNS
// =============================================================================
//
// This section covers advanced initialization patterns, property behaviors,
// and design patterns commonly used in iOS development.
//
// Topics Covered:
// - Memberwise Initializers
// - Designated vs Convenience Initializers
// - Required Initializers
// - Failable Initializers
// - Deinitializers
// - Computed Properties vs Methods
// - Lazy Properties
// - Property Observers
// - Type Properties and Methods
// - Singleton Pattern
//
// =============================================================================


// MARK: - Memberwise Initializers

/// A simple point demonstrating auto-generated memberwise init.
///
/// Structs automatically get a memberwise initializer that includes
/// all stored properties in declaration order.
struct Point {
    var x: Double
    var y: Double
    
    // Compiler generates: init(x: Double, y: Double)
}

let p = Point(x: 10, y: 20)


/// A rectangle showing memberwise init with default values.
///
/// Default values create optional parameters in the memberwise init.
/// You can omit any parameter that has a default value.
struct Rectangle {
    var width: Double = 100
    var height: Double = 100
    // Generates: init(width: Double = 100, height: Double = 100)
}

let r1 = Rectangle()                    // 100 x 100
let r2 = Rectangle(width: 50)           // 50 x 100
let r3 = Rectangle(height: 200)         // 100 x 200
let r4 = Rectangle(width: 50, height: 200)  // 50 x 200


/// A user showing how private properties affect memberwise init.
///
/// Private properties are NOT included in the public memberwise init.
struct UserStruct {
    var name: String
    private var id: UUID = UUID()
    // Memberwise init only includes 'name' (id is private)
}

let userStruct = UserStruct(name: "Aakash")


/// A person showing how to preserve memberwise init with custom inits.
///
/// Adding a custom init inside the struct REMOVES the memberwise init.
/// Solution: Put custom inits in an extension.
struct Person {
    var name: String
    var age: Int
}

extension Person {
    /// Custom convenience init in extension preserves memberwise init.
    init(name: String) {
        self.name = name
        self.age = 0
    }
}

let p1 = Person(name: "Aakash", age: 28)  // Memberwise (preserved!)
let p2 = Person(name: "Guest")             // Custom


// MARK: - Designated and Convenience Initializers

/// A vehicle demonstrating designated vs convenience initializers.
///
/// ## Designated Initializers
/// - Primary init that fully initializes all properties
/// - Must call superclass designated init
/// - A class must have at least one
///
/// ## Convenience Initializers
/// - Secondary, supporting inits
/// - Must call another init from the SAME class
/// - Eventually must call a designated init
class Vehicle {
    var wheels: Int
    var color: String
    
    /// Designated initializer - fully initializes all properties.
    init(wheels: Int, color: String) {
        self.wheels = wheels
        self.color = color
    }
    
    /// Convenience initializer - provides default color.
    convenience init(wheels: Int) {
        self.init(wheels: wheels, color: "Black")
    }
    
    /// Convenience initializer - provides all defaults.
    convenience init() {
        self.init(wheels: 4)
    }
}


/// A car subclass showing init delegation rules.
///
/// ## Subclass Init Rules
/// 1. Designated init must call super's designated init
/// 2. Convenience init must call self's init (not super)
/// 3. Convenience init eventually calls designated init
class Car: Vehicle {
    var brand: String
    
    /// Designated init - initializes own properties, then calls super.
    init(brand: String, color: String) {
        self.brand = brand
        super.init(wheels: 4, color: color)
    }
    
    /// Convenience init - calls self's designated init.
    convenience init(brand: String) {
        self.init(brand: brand, color: "Silver")
    }
    
    /// Override parent's designated init.
    convenience override init(wheels: Int, color: String) {
        self.init(brand: "Generic", color: color)
    }
}


// MARK: - Required Initializers

/// A base view requiring subclasses to implement coder init.
///
/// `required` ensures all subclasses implement the initializer.
/// Common for NSCoding conformance in UIKit.
class BaseView {
    var frame: CGRect
    
    init(frame: CGRect) {
        self.frame = frame
    }
    
    /// Required init - subclasses MUST implement this.
    required init?(coder: NSCoder) {
        self.frame = .zero
    }
}

/// A custom view showing required init implementation.
class CustomView: BaseView {
    var title: String
    
    init(frame: CGRect, title: String) {
        self.title = title
        super.init(frame: frame)
    }
    
    /// Must implement required init from superclass.
    required init?(coder: NSCoder) {
        self.title = ""
        super.init(coder: coder)
    }
}


// MARK: - Failable Initializers

/// A temperature type with validation in the initializer.
///
/// Failable initializers return `nil` for invalid input.
/// Declared with `init?` - returns Optional<Self>.
///
/// ## When to Use
/// - Invalid input that can't be corrected
/// - Resource loading that might fail
/// - Parsing that might not match expected format
struct Temperature {
    var celsius: Double
    
    /// Failable init - returns nil for impossible temperatures.
    init?(celsius: Double) {
        guard celsius >= -273.15 else {
            return nil  // Absolute zero violation
        }
        self.celsius = celsius
    }
    
    /// Failable init from Fahrenheit.
    init?(fahrenheit: Double) {
        let celsius = (fahrenheit - 32) * 5 / 9
        guard celsius >= -273.15 else {
            return nil
        }
        self.celsius = celsius
    }
}

let valid = Temperature(celsius: 25)      // Optional(Temperature)
let invalid = Temperature(celsius: -300)  // nil


/// An enum showing automatic failable raw value init.
///
/// Enums with raw values automatically get `init?(rawValue:)`.
enum Direction: String {
    case north, south, east, west
    
    // Automatically generated: init?(rawValue: String)
}

let dir = Direction(rawValue: "north")  // Optional(Direction.north)
let bad = Direction(rawValue: "up")      // nil


// MARK: - Deinitializers

/// A file handler demonstrating deinit for cleanup.
///
/// `deinit` is called when an instance is about to be deallocated.
/// Use it for cleanup: close files, remove observers, release resources.
///
/// ## Important Notes
/// - Only classes have deinit (not structs/enums)
/// - Called automatically, never manually
/// - Superclass deinit is called after subclass deinit
class FileHandler {
    let fileName: String
    private var fileHandle: FileHandle?
    
    init(fileName: String) {
        self.fileName = fileName
        self.fileHandle = FileHandle(forReadingAtPath: fileName)
        print("Opened file: \(fileName)")
    }
    
    /// Called when instance is deallocated - cleanup here.
    deinit {
        fileHandle?.closeFile()
        print("Closed file: \(fileName)")
    }
    
    func read() -> Data? {
        fileHandle?.readDataToEndOfFile()
    }
}


// MARK: - Computed Properties vs Methods

/// A circle demonstrating when to use properties vs methods.
///
/// ## Use Computed Property When:
/// - No parameters needed
/// - Returns quickly (O(1))
/// - Returns same value for same state
/// - Conceptually a "property" of the object
///
/// ## Use Method When:
/// - Takes parameters
/// - Has side effects
/// - Expensive operation
/// - Returns different values (randomness)
struct Circle {
    var radius: Double
    
    /// Computed property - conceptually describes the circle.
    var area: Double {
        .pi * radius * radius
    }
    
    /// Computed property with getter and setter.
    var diameter: Double {
        get { radius * 2 }
        set { radius = newValue / 2 }
    }
    
    /// Computed property - another descriptive attribute.
    var circumference: Double {
        2 * .pi * radius
    }
    
    /// Method - takes parameter, returns new instance.
    func scaled(by factor: Double) -> Circle {
        Circle(radius: radius * factor)
    }
    
    /// Method - takes parameter, performs calculation.
    func contains(point: (x: Double, y: Double)) -> Bool {
        let distance = sqrt(point.x * point.x + point.y * point.y)
        return distance <= radius
    }
}


// MARK: - Lazy Properties

/// A data processor demonstrating lazy vs computed properties.
///
/// ## Lazy Properties
/// - Calculated ONCE on first access
/// - Value is cached for subsequent accesses
/// - Must be `var` (value might not exist initially)
/// - Use for expensive computations needed rarely
///
/// ## Computed Properties
/// - Calculated EVERY access
/// - No caching
/// - Can be `var` or use get-only for read-only
struct DataProcessor {
    var rawData: [Int]
    
    /// Computed - recalculated every access.
    var sum: Int {
        print("Computing sum...")
        return rawData.reduce(0, +)
    }
    
    /// Lazy - calculated once, then cached.
    lazy var expensiveResult: [Int] = {
        print("Computing expensive result...")
        return rawData.map { $0 * $0 }.sorted()
    }()
}

// Usage:
// var processor = DataProcessor(rawData: [3, 1, 4, 1, 5])
// print(processor.sum)  // "Computing sum..." printed
// print(processor.sum)  // "Computing sum..." printed again!
// print(processor.expensiveResult)  // "Computing expensive result..." printed
// print(processor.expensiveResult)  // Uses cached value, no print


// MARK: - Property Observers

/// A step counter demonstrating willSet and didSet.
///
/// Property observers let you respond to value changes:
/// - `willSet`: Called BEFORE the value changes
/// - `didSet`: Called AFTER the value changes
///
/// ## Available Variables
/// - willSet: `newValue` is the incoming value
/// - didSet: `oldValue` is the previous value
class StepCounter {
    var totalSteps: Int = 0 {
        willSet {
            print("About to set steps to \(newValue)")
        }
        didSet {
            if totalSteps > oldValue {
                print("Added \(totalSteps - oldValue) steps")
            }
        }
    }
}


/// A settings manager using observers for validation and side effects.
class SettingsManager {
    var fontSize: Int = 14 {
        didSet {
            // Clamp to valid range
            if fontSize < 8 {
                fontSize = 8
            } else if fontSize > 72 {
                fontSize = 72
            }
            
            // Could notify observers here
        }
    }
}


// MARK: - Type Properties and Methods

/// An app config demonstrating static properties and methods.
///
/// Type properties belong to the TYPE, not instances.
/// Accessed via TypeName.property, not instance.property.
class AppConfig {
    /// Static stored property - shared by all instances.
    static var appName: String = "MyApp"
    static var version: String = "1.0.0"
    static var isDebug: Bool = false
    
    /// Static computed property.
    static var fullVersion: String {
        "\(appName) v\(version)\(isDebug ? " (Debug)" : "")"
    }
    
    /// Static method.
    static func configure(debug: Bool) {
        isDebug = debug
    }
}

// Usage:
// print(AppConfig.fullVersion)  // "MyApp v1.0.0"
// AppConfig.configure(debug: true)
// print(AppConfig.fullVersion)  // "MyApp v1.0.0 (Debug)"


/// Animals demonstrating class vs static type properties.
///
/// ## static vs class
/// - `static`: Cannot be overridden in subclasses
/// - `class`: CAN be overridden in subclasses
class Animal {
    /// class property - can be overridden.
    class var species: String {
        "Unknown"
    }
    
    /// static property - cannot be overridden.
    static var kingdom: String {
        "Animalia"
    }
}

class Dog: Animal {
    /// Override class property.
    override class var species: String {
        "Canis familiaris"
    }
    
    // Cannot override static
    // override static var kingdom: String { }  // Error!
}


// MARK: - Singleton Pattern

/// A network manager implementing the Singleton pattern.
///
/// Singleton ensures only ONE instance exists throughout the app.
///
/// ## Implementation
/// 1. Static `shared` property holds the single instance
/// 2. Private `init` prevents creating other instances
///
/// ## When to Use
/// - Shared resources (network, database, analytics)
/// - Configuration that should be consistent
/// - Expensive objects that should be reused
///
/// ## Caution
/// - Makes testing harder (use dependency injection when possible)
/// - Hidden dependencies in code
/// - State can be modified from anywhere
class NetworkManager {
    /// The shared singleton instance.
    static let shared = NetworkManager()
    
    /// Private init prevents external instantiation.
    private init() {
        // Setup code here
    }
    
    /// Fetches data from a URL.
    func fetch(url: URL) async throws -> Data {
        let (data, _) = try await URLSession.shared.data(from: url)
        return data
    }
}

// Usage:
// let data = try await NetworkManager.shared.fetch(url: someURL)
