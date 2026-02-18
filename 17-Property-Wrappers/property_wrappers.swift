//
//  property_wrappers.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 23/12/25.
//

import Foundation

// =============================================================================
// MARK: - PROPERTY WRAPPERS: REUSABLE PROPERTY LOGIC
// =============================================================================
//
// Philosophy: Property wrappers add a layer of separation between code that
// manages how a property is stored and the code that defines a property.
// They reduce boilerplate and encapsulate common patterns.
//
// Key Concepts:
// - `@propertyWrapper`: Marks a type as a property wrapper
// - `wrappedValue`: The actual value being stored/transformed
// - `projectedValue`: Additional access via `$property` syntax
// - Configuration: Pass parameters to customize behavior
//
// Common Use Cases:
// - Validation and transformation (trimming, clamping)
// - Thread safety (atomic access)
// - Persistence (UserDefaults, Keychain)
// - Observation and change tracking
// - Lazy initialization with reset capability
//
// =============================================================================


// MARK: - Basic Property Wrapper

/// A property wrapper that automatically trims whitespace from strings.
///
/// Any string assigned to a `@Trimmed` property will have leading
/// and trailing whitespace removed automatically.
///
/// ## Usage
/// ```swift
/// struct User {
///     @Trimmed var name: String
/// }
/// var user = User(name: "  Aakash  ")
/// print(user.name)  // "Aakash"
/// ```
@propertyWrapper
struct Trimmed {
    private var value: String = ""
    
    /// The trimmed string value.
    var wrappedValue: String {
        get { value }
        set { value = newValue.trimmingCharacters(in: .whitespaces) }
    }
    
    /// Initializes with an already-trimmed value.
    init(wrappedValue: String) {
        self.wrappedValue = wrappedValue // Calls setter
    }
}

/// Demonstrates @Trimmed usage.
struct User {
    @Trimmed var name: String
    @Trimmed var email: String
}

var user = User(name: "  Aakash  ", email: "  test@example.com  ")
print(user.name)   // "Aakash" (trimmed)
print(user.email)  // "test@example.com" (trimmed)

user.name = "  John  "
print(user.name)   // "John" (trimmed)


// MARK: - Property Wrapper with Configuration

/// A property wrapper that clamps values to a specified range.
///
/// Values outside the range are automatically clamped to the nearest bound.
///
/// ## Usage
/// ```swift
/// struct Player {
///     @Clamped(0...100) var health: Int = 100
/// }
/// var player = Player()
/// player.health = 150  // Clamped to 100
/// player.health = -10  // Clamped to 0
/// ```
///
/// - Parameter range: The closed range to clamp values to.
@propertyWrapper
struct Clamped<Value: Comparable> {
    private var value: Value
    private var range: ClosedRange<Value>
    
    /// The clamped value.
    var wrappedValue: Value {
        get { value }
        set { value = min(max(newValue, range.lowerBound), range.upperBound) }
    }
    
    /// Initializes with a value and range.
    init(wrappedValue: Value, _ range: ClosedRange<Value>) {
        self.range = range
        self.value = min(max(wrappedValue, range.lowerBound), range.upperBound)
    }
}

/// Demonstrates @Clamped usage.
struct Player {
    @Clamped(0...100) var health: Int = 100
    @Clamped(0...999) var score: Int = 0
    @Clamped(0...10) var level: Int = 1
}

var player = Player()
player.health = 150
print(player.health)  // 100 (clamped to max)

player.health = -50
print(player.health)  // 0 (clamped to min)

player.score = 500
print(player.score)   // 500 (within range)


// MARK: - Property Wrapper with Validator Closure

/// A property wrapper that validates values with a custom closure.
///
/// Invalid values are replaced with a fallback value.
///
/// ## Usage
/// ```swift
/// @Validated(
///     validator: { $0 >= 8 && $0 <= 72 },
///     fallback: 14
/// )
/// var fontSize: Int = 16
/// ```
@propertyWrapper
struct Validated<Value> {
    private var value: Value
    private let validator: (Value) -> Bool
    private let fallback: Value
    
    /// The validated value, or fallback if invalid.
    var wrappedValue: Value {
        get { value }
        set { value = validator(newValue) ? newValue : fallback }
    }
    
    /// Initializes with a validator and fallback.
    init(wrappedValue: Value, validator: @escaping (Value) -> Bool, fallback: Value) {
        self.validator = validator
        self.fallback = fallback
        self.value = validator(wrappedValue) ? wrappedValue : fallback
    }
}

/// Demonstrates @Validated usage.
struct Settings {
    @Validated(
        validator: { $0 >= 8 && $0 <= 72 },
        fallback: 14
    )
    var fontSize: Int = 16
    
    @Validated(
        validator: { $0.contains("@") && $0.contains(".") },
        fallback: ""
    )
    var email: String = ""
}

var settings = Settings()
settings.fontSize = 5
print(settings.fontSize)  // 14 (invalid, used fallback)

settings.fontSize = 20
print(settings.fontSize)  // 20 (valid)


// MARK: - Projected Value ($property)

/// A property wrapper with change observation via projected value.
///
/// Access the projected value using `$property` to set up observers.
///
/// ## Usage
/// ```swift
/// @Published var count: Int = 0
/// $count.observe { print("Changed to \($0)") }
/// count = 5  // Prints: "Changed to 5"
/// ```
@propertyWrapper
struct Published<Value> {
    private var value: Value
    private var onChange: ((Value) -> Void)?
    
    /// The current value, triggers onChange when set.
    var wrappedValue: Value {
        get { value }
        set {
            value = newValue
            onChange?(newValue)
        }
    }
    
    /// The projected value (accessed via $property).
    var projectedValue: Published<Value> {
        get { self }
        set { self = newValue }
    }
    
    init(wrappedValue: Value) {
        self.value = wrappedValue
    }
    
    /// Registers a change observer.
    mutating func observe(_ handler: @escaping (Value) -> Void) {
        self.onChange = handler
    }
}

/// Demonstrates @Published usage.
struct ViewModel {
    @Published var count: Int = 0
    @Published var name: String = ""
}

var vm = ViewModel()

// Access projected value with $
vm.$count.observe { newValue in
    print("Count changed to: \(newValue)")
}

vm.count = 5    // Prints: "Count changed to: 5"
vm.count = 10   // Prints: "Count changed to: 10"


// MARK: - Tracking History with Projected Value

/// A property wrapper that tracks the history of value changes.
///
/// Access the history array via `$property`.
///
/// ## Usage
/// ```swift
/// @Tracked var content: String = ""
/// content = "Hello"
/// content = "World"
/// print($content)  // ["", "Hello"]
/// ```
@propertyWrapper
struct Tracked<Value> {
    private var value: Value
    private(set) var history: [Value] = []
    
    /// The current value; previous value is added to history on change.
    var wrappedValue: Value {
        get { value }
        set {
            history.append(value)
            value = newValue
        }
    }
    
    /// The history of previous values.
    var projectedValue: [Value] {
        history
    }
    
    init(wrappedValue: Value) {
        self.value = wrappedValue
    }
}

/// Demonstrates @Tracked usage.
struct Document {
    @Tracked var content: String = ""
}

var doc = Document()
doc.content = "Hello"
doc.content = "Hello World"
doc.content = "Hello World!"

print(doc.content)    // "Hello World!"
print(doc.$content)   // ["", "Hello", "Hello World"]


// MARK: - UserDefaults Property Wrapper

/// A property wrapper for UserDefaults persistence.
///
/// Values are automatically saved to and loaded from UserDefaults.
///
/// ## Usage
/// ```swift
/// @UserDefault(key: "isDarkMode")
/// var isDarkMode: Bool = false
/// ```
@propertyWrapper
struct UserDefault<Value> {
    let key: String
    let defaultValue: Value
    let container: UserDefaults
    
    /// The persisted value, or default if not set.
    var wrappedValue: Value {
        get {
            container.object(forKey: key) as? Value ?? defaultValue
        }
        set {
            container.set(newValue, forKey: key)
        }
    }
    
    init(wrappedValue: Value, key: String, container: UserDefaults = .standard) {
        self.key = key
        self.defaultValue = wrappedValue
        self.container = container
    }
}

/// Demonstrates @UserDefault usage.
struct AppSettings {
    @UserDefault(key: "isDarkMode")
    var isDarkMode: Bool = false
    
    @UserDefault(key: "username")
    var username: String = "Guest"
    
    @UserDefault(key: "launchCount")
    var launchCount: Int = 0
}

var appSettings = AppSettings()
appSettings.isDarkMode = true
print(appSettings.isDarkMode)  // true (persisted)


// MARK: - Thread-Safe Atomic Property Wrapper

/// A property wrapper providing thread-safe access using NSLock.
///
/// Ensures reads and writes are atomic.
///
/// ## Usage
/// ```swift
/// class Counter {
///     @Atomic var count: Int = 0
/// }
/// ```
@propertyWrapper
struct Atomic<Value> {
    private var value: Value
    private var lock = NSLock()
    
    /// Thread-safe access to the value.
    var wrappedValue: Value {
        get {
            lock.lock()
            defer { lock.unlock() }
            return value
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            value = newValue
        }
    }
    
    init(wrappedValue: Value) {
        self.value = wrappedValue
    }
}

/// Demonstrates @Atomic usage.
class Counter {
    @Atomic var count: Int = 0
}


// MARK: - Resettable Lazy Property Wrapper

/// A property wrapper for lazy initialization with reset capability.
///
/// The value is computed lazily on first access and can be reset.
///
/// ## Usage
/// ```swift
/// @ResettableLazy var data: [Int] = {
///     print("Computing...")
///     return Array(1...1000)
/// }()
///
/// print(data.count)  // Prints "Computing...", then "1000"
/// print(data.count)  // Just "1000" (cached)
/// $data.reset()      // Clears cache
/// print(data.count)  // Prints "Computing..." again
/// ```
@propertyWrapper
struct ResettableLazy<Value> {
    private var value: Value?
    private let initializer: () -> Value
    
    /// The lazily-initialized value.
    var wrappedValue: Value {
        mutating get {
            if value == nil {
                value = initializer()
            }
            return value!
        }
        set {
            value = newValue
        }
    }
    
    /// Provides access to the reset() method.
    var projectedValue: Self {
        get { self }
        set { self = newValue }
    }
    
    init(wrappedValue: @autoclosure @escaping () -> Value) {
        self.initializer = wrappedValue
    }
    
    /// Clears the cached value, causing recomputation on next access.
    mutating func reset() {
        value = nil
    }
}

/// Demonstrates @ResettableLazy usage.
struct ExpensiveResource {
    @ResettableLazy var data: [Int] = {
        print("Computing expensive data...")
        return Array(1...1000)
    }()
}

var resource = ExpensiveResource()
print(resource.data.count)  // Prints "Computing expensive data..." then "1000"
print(resource.data.count)  // Just "1000" (cached)
resource.$data.reset()
print(resource.data.count)  // Prints "Computing expensive data..." again


// MARK: - SwiftUI Property Wrappers Reference

/*
 ┌─────────────────────────────────────────────────────────────────────────┐
 │                    SwiftUI PROPERTY WRAPPERS                            │
 ├─────────────────────────────────────────────────────────────────────────┤
 │                                                                         │
 │  STATE MANAGEMENT:                                                      │
 │  @State           - View-local mutable state                           │
 │  @Binding         - Two-way connection to state                        │
 │  @StateObject     - Create and own an observable object                │
 │  @ObservedObject  - Reference an external observable object            │
 │  @Observable      - Observation in Swift 5.9+ (macro)                  │
 │                                                                         │
 │  ENVIRONMENT:                                                           │
 │  @Environment     - Read environment values                            │
 │  @EnvironmentObject - Observable object from environment               │
 │                                                                         │
 │  PERSISTENCE:                                                           │
 │  @AppStorage      - UserDefaults binding                               │
 │  @SceneStorage    - Scene-specific storage                             │
 │                                                                         │
 │  INTERACTION:                                                           │
 │  @FocusState      - Focus management                                   │
 │  @GestureState    - Gesture state                                      │
 │                                                                         │
 │  Full coverage in SwiftUI session!                                     │
 └─────────────────────────────────────────────────────────────────────────┘
 */
