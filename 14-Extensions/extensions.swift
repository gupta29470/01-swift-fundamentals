//
//  extensions.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 15/12/25.
//

import Foundation

// =============================================================================
// MARK: - EXTENSIONS: ADDING FUNCTIONALITY TO EXISTING TYPES
// =============================================================================
//
// Philosophy: Extensions add new functionality to existing types without
// subclassing. You can extend types you don't own (String, Array, UIKit classes).
// This is one of Swift's most powerful features.
//
// What Extensions CAN Do:
// - Add computed properties
// - Add methods (instance and type)
// - Add new initializers
// - Add subscripts
// - Define nested types
// - Make types conform to protocols
//
// What Extensions CANNOT Do:
// - Add stored properties
// - Override existing functionality
// - Add property observers to existing properties
//
// =============================================================================


// MARK: - Basic Extensions: Computed Properties

/// Adds validation and utility computed properties to String.
///
/// These properties extend String's functionality without modifying
/// the original type or requiring subclassing.
extension String {
    /// Validates if the string is a properly formatted email address.
    ///
    /// Uses regex pattern matching to check email format.
    /// - Returns: True if the string matches email pattern.
    var isValidEmail: Bool {
        let pattern = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return self.range(of: pattern, options: .regularExpression) != nil
    }
    
    /// Checks if the string contains only whitespace.
    /// - Returns: True if trimmed string is empty.
    var isBlank: Bool {
        self.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    /// Counts the number of words in the string.
    /// - Returns: Number of space-separated words.
    var wordCount: Int {
        self.split(separator: " ").count
    }
    
    /// Returns the string with characters in reverse order.
    var reversed: String {
        String(self.reversed())
    }
}

// Usage:
// "test@example.com".isValidEmail  // true
// "   ".isBlank                     // true
// "Hello World".wordCount           // 2
// "Swift".reversed                  // "tfiwS"


// MARK: - Extension Methods

/// Adds utility methods to String.
extension String {
    /// Truncates the string to a maximum length with trailing indicator.
    ///
    /// - Parameters:
    ///   - length: Maximum character count before truncation.
    ///   - trailing: String to append when truncated (default: "...").
    /// - Returns: Truncated string or original if within length.
    func truncated(to length: Int, trailing: String = "...") -> String {
        if self.count <= length {
            return self
        }
        
        return String(self.prefix(length)) + trailing
    }
    
    /// Pads the string to a minimum length.
    ///
    /// - Parameters:
    ///   - length: Minimum length for the result.
    ///   - character: Character to use for padding (default: space).
    /// - Returns: Padded string or original if already long enough.
    func padded(to length: Int, with character: Character = " ") -> String {
        if self.count >= length {
            return self
        }
        
        return self + String(repeating: character, count: length - self.count)
    }
    
    /// Capitalizes the first letter of the string in place.
    mutating func capitalizeFirstLetter() {
        self = self.prefix(1).uppercased() + self.dropFirst()
    }
}

// Usage:
// "Hello World, this is a long string".truncated(to: 15)  // "Hello World, th..."
// "Hi".padded(to: 10)                                      // "Hi        "


// MARK: - Extension Initializers

/// Adds a convenience initializer to String.
extension String {
    /// Creates a string by repeating another string.
    ///
    /// - Parameters:
    ///   - string: The string to repeat.
    ///   - count: Number of times to repeat.
    init(repeating string: String, count: Int) {
        self = Array(repeating: string, count: count).joined()
    }
}

let stars = String(repeating: "⭐", count: 5)  // "⭐⭐⭐⭐⭐"


// MARK: - Constrained Extensions: Numeric Arrays

/// Adds sum computation to arrays of numeric types.
///
/// The `where Element: Numeric` constraint means this extension
/// only applies to arrays containing numeric types.
extension Array where Element: Numeric {
    /// The sum of all elements.
    var sum: Element {
        reduce(0, +)
    }
}

/// Adds average computation to arrays of integer types.
extension Array where Element: BinaryInteger {
    /// The average of all elements as a Double.
    var average: Double {
        guard !isEmpty else { return 0 }
        return Double(sum) / Double(count)
    }
}

/// Adds average computation to arrays of floating-point types.
extension Array where Element: FloatingPoint {
    /// The average of all elements.
    var average: Element {
        guard !isEmpty else { return 0 }
        return sum / Element(count)
    }
}

// Usage:
// [1, 2, 3, 4, 5].sum      // 15
// [1, 2, 3, 4, 5].average  // 3.0
// ["a", "b"].sum           // ❌ Error - String is not Numeric


// MARK: - Constrained Extensions: Equatable Arrays

/// Adds deduplication and counting to arrays of equatable types.
extension Array where Element: Equatable {
    /// Returns a new array with duplicate elements removed.
    ///
    /// Preserves the order of first occurrences.
    func removingDuplicates() -> [Element] {
        var result: [Element] = []
        
        for element in self {
            if !result.contains(element) {
                result.append(element)
            }
        }
        
        return result
    }
    
    /// Removes duplicate elements in place.
    mutating func removeDuplicates() {
        self = removingDuplicates()
    }
    
    /// Counts occurrences of a specific element.
    /// - Parameter element: The element to count.
    /// - Returns: Number of times the element appears.
    func count(of element: Element) -> Int {
        filter { $0 == element }.count
    }
}

// Usage:
// [1, 2, 2, 3, 3, 3].removingDuplicates()  // [1, 2, 3]
// [1, 2, 1, 2, 1].count(of: 1)              // 3


// MARK: - Constrained Extensions: Comparable Arrays

/// Adds min/max and sorting checks to arrays of comparable types.
extension Array where Element: Comparable {
    /// Returns both minimum and maximum elements.
    var minMax: (min: Element, max: Element)? {
        guard let min = self.min(), let max = self.max() else {
            return nil
        }
        
        return (min, max)
    }
    
    /// Checks if the array is sorted.
    /// - Parameter ascending: Check for ascending (true) or descending (false) order.
    /// - Returns: True if sorted in the specified order.
    func isSorted(ascending: Bool = true) -> Bool {
        guard count > 1 else {
            return true
        }
        
        for i in 1..<count {
            if ascending && self[i - 1] > self[i] { return false }
            if !ascending && self[i - 1] < self[i] { return false }
        }
        
        return true
    }
}


// MARK: - Optional Extensions

/// Adds convenience methods to optional strings.
extension Optional where Wrapped == String {
    /// Returns the unwrapped string or an empty string.
    var orEmpty: String {
        self ?? ""
    }
    
    /// Checks if the optional is nil or contains an empty string.
    var isNilOrEmpty: Bool {
        switch self {
        case .none:
            return true
        case .some(let value):
            return value.isEmpty
        }
    }
}

let name: String? = nil
print(name.orEmpty)      // ""
print(name.isNilOrEmpty) // true


/// Adds throwing unwrap methods to any optional.
extension Optional {
    /// Unwraps the optional or throws the provided error.
    ///
    /// - Parameter error: The error to throw if nil.
    /// - Returns: The unwrapped value.
    /// - Throws: The provided error if optional is nil.
    func unwrap(or error: Error) throws -> Wrapped {
        guard let value = self else {
            throw error
        }
        
        return value
    }
    
    /// Unwraps the optional or throws an error with the message.
    ///
    /// - Parameter message: Error message if nil.
    /// - Returns: The unwrapped value.
    /// - Throws: NSError with the message if optional is nil.
    func unwrap(orThrow message: String) throws -> Wrapped {
        guard let value = self else {
            throw NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])
        }
        
        return value
    }
}

// Usage:
// let value = try optionalInt.unwrap(orThrow: "Value was nil")


// MARK: - Protocol Extensions (Protocol-Oriented Programming)

/// A protocol for types that can describe themselves.
protocol Describable {
    var description: String { get }
}

/// Default implementations for Describable.
extension Describable {
    /// Default description using Swift's String(describing:).
    var description: String {
        return String(describing: self)
    }
    
    /// Prints the description to console.
    func describe() {
        print(description)
    }
}

/// A product that overrides the default description.
struct Product: Describable {
    let name: String
    let price: Double
    
    /// Custom description showing name and price.
    var description: String {
        return "\(name): $\(price)"
    }
}

/// A category that uses the default description.
struct Category: Describable {
    let name: String
    // Uses default description
}


// MARK: - Protocol Extension with Identity

/// A protocol for identifiable types.
protocol Identifiable {
    var id: String { get }
}

/// Adds utility methods to Identifiable types.
extension Identifiable {
    /// Returns a prefixed unique identifier.
    var uniqueIdentifier: String {
        return "ID-\(id)"
    }
    
    /// Checks if this matches another instance (requires Equatable).
    func matches(_ other: Self) -> Bool where Self: Equatable {
        return self == other
    }
}


// MARK: - Container Protocol with Constrained Extensions

/// A protocol for types that contain items.
protocol Container {
    associatedtype Item
    var items: [Item] { get set }
    mutating func add(_ item: Item)
}

/// Default implementations for all Containers.
extension Container {
    /// Default add implementation.
    mutating func add(_ item: Item) {
        items.append(item)
    }
    
    /// Number of items in the container.
    var count: Int { items.count }
    
    /// Whether the container is empty.
    var isEmpty: Bool { items.isEmpty }
}

/// Methods only available when items are Equatable.
extension Container where Item: Equatable {
    /// Checks if the container contains an item.
    mutating func contains(_ item: Item) -> Bool {
        return items.contains(item)
    }
    
    /// Removes all occurrences of an item.
    mutating func remove(_ item: Item) {
        items.removeAll { $0 == item }
    }
}

/// Methods only available when items are Numeric.
extension Container where Item: Numeric {
    /// The sum of all items.
    var total: Item {
        items.reduce(0, +)
    }
}

/// A container for integers.
struct NumericContainer: Container {
    var items: [Int] = []
}

var numbers = NumericContainer()
numbers.add(10)
numbers.add(20)
print(numbers.total)     // 30
print(numbers.contains(10))  // true


// MARK: - Date Extensions

/// Adds convenience properties and methods to Date.
extension Date {
    /// Whether this date is today.
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }
    
    /// Whether this date was yesterday.
    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(self)
    }
    
    /// Whether this date is tomorrow.
    var isTomorrow: Bool {
        Calendar.current.isDateInTomorrow(self)
    }
    
    /// Whether this date falls on a weekend.
    var isWeekend: Bool {
        Calendar.current.isDateInWeekend(self)
    }
    
    /// The start of the day (midnight).
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    /// The end of the day (23:59:59).
    var endOfDay: Date {
        Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: self) ?? self
    }
    
    /// Returns a new date by adding days.
    func adding(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }
    
    /// Returns a new date by adding hours.
    func adding(hours: Int) -> Date {
        Calendar.current.date(byAdding: .hour, value: hours, to: self) ?? self
    }
    
    /// Formats the date using a format string.
    func formatted(as format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        return formatter.string(from: self)
    }
    
    /// Returns a human-readable relative description.
    var relativeDescription: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: self, relativeTo: Date())
    }
    
    /// Calculates the time interval between two dates.
    static func - (lhs: Date, rhs: Date) -> TimeInterval {
        lhs.timeIntervalSince(rhs)
    }
}

let now = Date()
print(now.isToday)                    // true
print(now.formatted(as: "yyyy-MM-dd")) // "2024-01-15"
print(now.adding(days: 7).relativeDescription)  // "in 1 week"


// MARK: - Int Extensions

/// Adds utility properties and methods to Int.
extension Int {
    /// Whether this integer is even.
    var isEven: Bool { self % 2 == 0 }
    
    /// Whether this integer is odd.
    var isOdd: Bool { self % 2 != 0 }
    
    /// Whether this integer is positive.
    var isPositive: Bool { self > 0 }
    
    /// Whether this integer is negative.
    var isNegative: Bool { self < 0 }
    
    /// The individual digits as an array.
    var digits: [Int] {
        String(abs(self)).compactMap { $0.wholeNumberValue }
    }
    
    /// Executes a closure this many times.
    func times(_ closure: () -> Void) {
        guard self > 0 else { return }
        for _ in 0..<self {
            closure()
        }
    }
    
    /// Executes a closure with the index this many times.
    func times(_ closure: (Int) -> Void) {
        guard self > 0 else { return }
        for i in 0..<self {
            closure(i)
        }
    }
    
    /// Returns the ordinal representation (1st, 2nd, 3rd, etc.).
    var ordinal: String {
        var suffix: String
        let ones = self % 10
        let tens = (self / 10) % 10
        
        if tens == 1 {
            suffix = "th"
        } else {
            switch ones {
            case 1: suffix = "st"
            case 2: suffix = "nd"
            case 3: suffix = "rd"
            default: suffix = "th"
            }
        }
        
        return "\(self)\(suffix)"
    }
}

print(42.isEven)     // true
print(12345.digits)  // [1, 2, 3, 4, 5]
3.times { print("Hello") }  // Prints "Hello" 3 times
print(1.ordinal)     // "1st"
print(23.ordinal)    // "23rd"


// MARK: - Double Extensions

/// Adds mathematical and formatting utilities to Double.
extension Double {
    /// The square of this number.
    var squared: Double { self * self }
    
    /// The cube of this number.
    var cubed: Double { self * self * self }
    
    /// The square root of this number.
    var squareRoot: Double { Darwin.sqrt(self) }
    
    /// Rounds to a specified number of decimal places.
    func rounded(toPlaces places: Int) -> Double {
        let multiplier = pow(10.0, Double(places))
        return (self * multiplier).rounded() / multiplier
    }
    
    /// Formats as a percentage string.
    var asPercentage: String {
        String(format: "%.1f%%", self * 100)
    }
    
    /// Formats as a localized currency string.
    var asCurrency: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: NSNumber(value: self)) ?? "$\(self)"
    }
}

print(3.14159.rounded(toPlaces: 2))  // 3.14
print(0.756.asPercentage)             // "75.6%"
print(1234.56.asCurrency)             // "$1,234.56"


// MARK: - Collection Extensions

/// Adds safety and utility methods to all Collections.
extension Collection {
    /// Whether the collection is NOT empty.
    var isNotEmpty: Bool { !isEmpty }
    
    /// Safe subscript that returns nil for out-of-bounds indices.
    ///
    /// Prevents crashes when accessing invalid indices.
    /// - Parameter index: The index to access.
    /// - Returns: The element at index, or nil if out of bounds.
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

let array = [1, 2, 3]
print(array[safe: 5] as Any)  // nil (no crash!)
