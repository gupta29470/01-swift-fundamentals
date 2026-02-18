//
//  subscripts.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 21/12/25.
//

// =============================================================================
// MARK: - SUBSCRIPTS: SHORTCUT ACCESS TO ELEMENTS
// =============================================================================
//
// Philosophy: Subscripts provide shortcut access to elements of a collection,
// list, or sequence. You can define multiple subscripts for a single type.
//
// Key Concepts:
// - Read-Write Subscripts: Can get and set values
// - Read-Only Subscripts: Can only get values
// - Multiple Subscripts: Overload with different parameter types
// - Type Subscripts: Called on the type itself (static)
// - Dynamic Member Lookup: Property-like syntax for subscripts
//
// Syntax:
//   subscript(parameters) -> ReturnType {
//       get { return value }
//       set { /* use newValue */ }
//   }
//
// =============================================================================


// MARK: - Basic Read-Write Subscript

/// A 2D matrix with row/column subscript access.
///
/// Stores values in a flat array but provides 2D subscript interface.
///
/// ## Usage
/// ```swift
/// var matrix = Matrix(rows: 3, columns: 3)
/// matrix[0, 0] = 1.0  // Set value
/// let val = matrix[1, 1]  // Get value
/// ```
struct Matrix {
    let rows: Int
    let columns: Int
    private var grid: [Double]
    
    init(rows: Int, columns: Int, defaultValue: Double = 0) {
        self.rows = rows
        self.columns = columns
        grid = Array(repeating: defaultValue, count: rows * columns)
    }
    
    /// Validates that the given indices are within bounds.
    private func indexIsValid(row: Int, column: Int) -> Bool {
        row >= 0 && column >= 0 && row < rows && column < columns
    }
    
    /// Accesses the element at the specified row and column.
    ///
    /// - Parameters:
    ///   - row: The row index (0-based).
    ///   - column: The column index (0-based).
    /// - Returns: The value at the specified position.
    /// - Precondition: Row and column must be within bounds.
    subscript(row: Int, column: Int) -> Double {
        get {
            assert(indexIsValid(row: row, column: column), "Index out of range")
            return grid[(row * columns) + column]
        }
        set {
            assert(indexIsValid(row: row, column: column), "Index out of range")
            grid[(row * columns) + column] = newValue
        }
    }
}

var matrix = Matrix(rows: 3, columns: 3)
matrix[0, 0] = 1.0
matrix[1, 1] = 2.0
matrix[2, 2] = 3.0
print(matrix[1, 1])  // 2.0


// MARK: - Read-Only Subscript

/// A times table with read-only subscript access.
///
/// Computes values on-the-fly rather than storing them.
/// Read-only subscripts omit the `set` block.
///
/// ## Usage
/// ```swift
/// let table = TimesTable(multiplier: 3)
/// table[6]  // 18 (3 × 6)
/// ```
struct TimesTable {
    let multiplier: Int
    
    /// Returns the multiplication result.
    /// - Parameter index: The number to multiply by.
    /// - Returns: multiplier × index
    subscript(index: Int) -> Int {
        multiplier * index  // No set - read-only
    }
}

let threeTimesTable = TimesTable(multiplier: 3)
print(threeTimesTable[6])  // 18


// MARK: - Multiple Subscripts (Overloading)

/// A data store with multiple subscript types.
///
/// Demonstrates subscript overloading - same type can have multiple
/// subscripts with different parameter types or labels.
struct DataStore {
    private var stringData: [String: String] = [:]
    private var intData: [Int: String] = [:]
    private var items: [String] = []
    
    /// Subscript by String key.
    subscript(key: String) -> String? {
        get { stringData[key] }
        set { stringData[key] = newValue }
    }
    
    /// Subscript by Int key.
    subscript(key: Int) -> String? {
        get { intData[key] }
        set { intData[key] = newValue }
    }
    
    /// Subscript by labeled index (different from Int key).
    ///
    /// Parameter labels differentiate this from the Int subscript.
    subscript(index index: Int) -> String? {
        get {
            guard index >= 0 && index < items.count else { return nil }
            return items[index]
        }
        
        set {
            guard index >= 0 && index < items.count, let value = newValue else { return }
            items[index] = value
        }
    }
    
    /// Subscript with a range of indices.
    subscript(range: Range<Int>) -> [String] {
        get {
            Array(items[range])
        }
        
        set {
            items.replaceSubrange(range, with: newValue)
        }
    }
    
    /// Adds an item to the items array.
    mutating func addItem(_ item: String) {
        items.append(item)
    }
}

var store = DataStore()
store["name"] = "Aakash"        // String subscript
store[1] = "First item"         // Int subscript
store.addItem("Apple")
store.addItem("Banana")
print(store[index: 0] as Any)   // "Apple"
print(store[0..<2])             // ["Apple", "Banana"]


// MARK: - Type Subscripts (static)

/// Planets with static subscript for position-based lookup.
///
/// Type subscripts are called on the type itself, not instances.
/// Use `static` for types or `class` for overridable class subscripts.
enum Planet: Int, CaseIterable {
    case mercury = 1, venus, earth, mars, jupiter, saturn, uranus, neptune
    
    /// Looks up a planet by its position from the sun.
    /// - Parameter position: Position from sun (1-8).
    /// - Returns: The planet at that position, or nil.
    static subscript(position: Int) -> Planet? {
        allCases.first { $0.rawValue == position }
    }
}

let earth = Planet[3]  // Optional(Planet.earth)


/// App configuration with static subscript access.
///
/// Provides dictionary-like access to configuration values
/// at the type level.
struct Configuration {
    private static var settings: [String: Any] = [
        "darkMode": false,
        "fontSize": 14,
        "language": "en"
    ]
    
    /// Accesses a setting by key.
    static subscript(key: String) -> Any? {
        get { settings[key] }
        set { settings[key] = newValue }
    }
    
    /// Accesses a setting with a typed default value.
    ///
    /// Provides type-safe access with fallback.
    static subscript<T>(key: String, default defaultValue: T) -> T {
        get { (settings[key] as? T) ?? defaultValue }
        set { settings[key] = newValue }
    }
}

Configuration["darkMode"] = true
let fontSize: Int = Configuration["fontSize", default: 12]
print(fontSize)  // 14


// MARK: - Advanced Subscript with Default Parameters

/// A generic grid with safe access and custom defaults.
///
/// Demonstrates subscripts with multiple parameters including defaults.
struct Grid<T> {
    private var data: [[T]]
    let defaultValue: T
    
    init(rows: Int, columns: Int, defaultValue: T) {
        self.defaultValue = defaultValue
        self.data = Array(repeating: Array(repeating: defaultValue, count: columns), count: rows)
    }
    
    /// Accesses grid elements with optional custom default.
    ///
    /// - Parameters:
    ///   - row: Row index.
    ///   - column: Column index.
    ///   - defaultValue: Custom default for out-of-bounds access.
    /// - Returns: The value or appropriate default.
    subscript(row: Int, column: Int, default defaultValue: T? = nil) -> T {
        get {
            guard row >= 0 && row < data.count && column >= 0 && column < data[row].count else {
                return defaultValue ?? self.defaultValue
            }
            
            return data[row][column]
        }
        
        set {
            guard row >= 0 && row < data.count,
                  column >= 0 && column < data[row].count else {
                return
            }
            data[row][column] = newValue
        }
    }
}

var grid = Grid(rows: 3, columns: 3, defaultValue: 0)
grid[1, 1] = 5
print(grid[1, 1])                    // 5
print(grid[10, 10])                  // 0 (default)
print(grid[10, 10, default: -1])     // -1 (custom default)


// MARK: - KeyPath Subscript

/// A person for demonstrating KeyPath subscript.
struct Person {
    var name: String
    var age: Int
    var email: String
}

/// Adds KeyPath-based subscript to arrays.
///
/// Allows extracting a specific property from all elements.
extension Array {
    /// Extracts values at a KeyPath from all elements.
    ///
    /// - Parameter keyPath: The property path to extract.
    /// - Returns: Array of property values.
    ///
    /// ## Example
    /// ```swift
    /// let names = people[keyPath: \.name]  // ["Alice", "Bob"]
    /// ```
    subscript<T>(keyPath keyPath: KeyPath<Element, T>) -> [T] {
        map { $0[keyPath: keyPath] }
    }
}

let people = [
    Person(name: "Alice", age: 30, email: "alice@example.com"),
    Person(name: "Bob", age: 25, email: "bob@example.com"),
    Person(name: "Charlie", age: 35, email: "charlie@example.com")
]

let names = people[keyPath: \.name]  // ["Alice", "Bob", "Charlie"]
let ages = people[keyPath: \.age]    // [30, 25, 35]


// MARK: - Dynamic Member Lookup

/// A JSON wrapper with property-style access.
///
/// `@dynamicMemberLookup` allows using dot syntax for subscript access.
/// The compiler converts `json.name` to `json[dynamicMember: "name"]`.
///
/// ## Usage
/// ```swift
/// let json = JSON(["name": "Aakash"])
/// let name: String? = json.name  // Uses subscript
/// ```
@dynamicMemberLookup
struct JSON {
    private var data: [String: Any]
    
    init(_ data: [String: Any]) {
        self.data = data
    }
    
    /// Accesses nested JSON objects.
    subscript(dynamicMember key: String) -> JSON? {
        guard let value = data[key] else { return nil }
        
        if let dict = value as? [String: Any] {
            return JSON(dict)
        }
        
        return nil
    }
    
    /// Accesses String values.
    subscript(dynamicMember key: String) -> String? {
        data[key] as? String
    }
    
    /// Accesses Int values.
    subscript(dynamicMember key: String) -> Int? {
        data[key] as? Int
    }
}

let json = JSON([
    "name": "Aakash",
    "age": 28,
    "address": [
        "city": "Nagpur",
        "country": "India"
    ]
])

let jsonName: String? = json.name         // "Aakash"
let jsonAge: Int? = json.age              // 28
let city: String? = json.address?.city    // "Nagpur"
