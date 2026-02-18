//
//  collections.swift
//
//  Created by Aakash Madhavlal Gupta on 27/11/25.
//
//  This file demonstrates Swift's collection types:
//  - Array: Ordered collections
//  - Dictionary: Key-value storage
//  - Set: Unique unordered values
//  - Tuple: Lightweight grouping
//  - Higher-order functions (map, filter, reduce)
//

import Foundation


// MARK: - Array - Ordered Collection
// ===========================================================================
/// # Array: Ordered Collection of Same-Type Elements
///
/// Arrays store values in a specific order and allow duplicate values.
/// They're the most commonly used collection in Swift.
///
/// ## Key Characteristics:
/// - Ordered by insertion
/// - Allows duplicates
/// - O(1) access by index
/// - O(n) search by value
/// - Value type with Copy-on-Write


// MARK: Creation
/// Different ways to create arrays in Swift.

/// Empty array - type must be specified.
var numbers: [Int] = []

/// Empty array using initializer syntax.
var numbers2 = [Int]()

/// Array with initial values - type inferred as [Int].
var numbers3: [Int] = [1, 2, 3, 4]

/// Type can be inferred from the values.
var numbers4 = [1, 2, 3]

/// Create array with repeating value.
/// Useful for initializing fixed-size arrays.
var zeros = Array(repeating: 0, count: 5)
print(zeros)  // [0, 0, 0, 0, 0]


// MARK: Accessing Elements
/// # Safe vs Unsafe Array Access
///
/// Direct index access crashes if out of bounds.
/// Use optional accessors for safety.

print(numbers3[0])   // 1 - first element
print(numbers3[3])   // 4 - last element (0-indexed)
// numbers3[10]      // ❌ CRASH! Index out of range

/// Safe optional access - returns nil instead of crashing.
let safeFirst = numbers3.first  // Optional(1)
let safeLast = numbers3.last    // Optional(4)
print(safeFirst as Any)
print(safeLast as Any)


// MARK: Range Access
/// # Slicing Arrays with Ranges
///
/// Range access returns ArraySlice, which shares storage with original.
/// Convert to Array if you need an independent copy.

let slice = numbers3[0...1]        // ArraySlice: [1, 2]
print(slice)
let subArray = Array(numbers3[0...1])  // Array: [1, 2]
print(subArray)


// MARK: Adding Elements
/// # Mutating Array Contents
///
/// Arrays provide multiple ways to add elements.
/// All mutations require the array to be declared with `var`.

var mutable = [1, 2, 3]

/// Append single element to end - O(1) amortized.
mutable.append(4)
print(mutable)  // [1, 2, 3, 4]

/// Append multiple elements.
mutable.append(contentsOf: [5, 6])
print(mutable)  // [1, 2, 3, 4, 5, 6]

/// Insert at specific position - O(n) as elements must shift.
mutable.insert(0, at: 0)
print(mutable)  // [0, 1, 2, 3, 4, 5, 6]

/// Concatenation operator.
mutable += [7, 8]
print(mutable)  // [0, 1, 2, 3, 4, 5, 6, 7, 8]


// MARK: Removing Elements
/// # Removing Elements from Arrays
///
/// Swift provides several removal methods.
/// Most return the removed element.

print(mutable.removeLast())   // Returns 8, array is now [0...7]
print(mutable.removeFirst())  // Returns 0, array is now [1...7]
mutable.remove(at: 2)         // Removes element at index 2
mutable.removeAll { $0 % 2 == 0 }  // Remove all even numbers
mutable.removeAll()           // Empty the array


// MARK: Finding Elements
/// # Searching in Arrays
///
/// Arrays provide various search methods.
/// Remember: contains() is O(n) for arrays!

let numbers5 = [1, 2, 3, 4, 5, 3]

/// Check if value exists.
print(numbers5.contains(5))         // true

/// Find index of first occurrence.
print(numbers5.firstIndex(of: 3) as Any)  // Optional(2)

/// Find index of last occurrence.
print(numbers5.lastIndex(of: 3) as Any)   // Optional(5)

/// Find first element matching condition.
print(numbers5.first { $0 > 3 } as Any)   // Optional(4)

/// Find index of first element matching condition.
print(numbers5.firstIndex { $0 > 3 } as Any)  // Optional(3)


// MARK: Transforming Arrays
/// # Higher-Order Functions for Transformation
///
/// These functional methods create new arrays without mutating the original.

/// map: Transform each element.
let doubled = numbers5.map { $0 * 2 }
print(doubled)  // [2, 4, 6, 8, 10, 6]

/// filter: Keep elements matching condition.
let evens = numbers5.filter { $0 % 2 == 0 }
print(evens)  // [2, 4]

/// reduce: Combine all elements into single value.
let sum = numbers5.reduce(0) { $0 + $1 }
print(sum)  // 18

/// reduce with operator shorthand.
let sum2 = numbers5.reduce(0, +)
print(sum2)  // 18

/// compactMap: Transform and remove nils.
let strings = ["1", "2", "three", "4"]
let parsed = strings.compactMap { Int($0) }
print(parsed)  // [1, 2, 4]

/// flatMap: Transform and flatten nested arrays.
let nested = [[1, 2], [3, 4], [5]]
let flat = nested.flatMap { $0 }
print(flat)  // [1, 2, 3, 4, 5]


// MARK: Sorting
/// # Sorting Arrays
///
/// sort() mutates in-place, sorted() returns new array.

var unsorted = [3, 1, 4, 1, 5]

/// In-place ascending sort.
unsorted.sort()
print(unsorted)  // [1, 1, 3, 4, 5]

/// In-place descending sort.
unsorted.sort(by: >)
print(unsorted)  // [5, 4, 3, 1, 1]

/// Non-mutating sort - returns new array.
let sorted = unsorted.sorted()
print(sorted)  // [1, 1, 3, 4, 5]


// MARK: Complex Sorting
/// A simple person struct for demonstrating custom sorting.
struct Person {
    let name: String
    let age: Int
}

var people = [
    Person(name: "Aakash", age: 26),
    Person(name: "Nehal", age: 28)
]

/// Sort by age.
people.sort { $0.age < $1.age }

/// Sort by name.
people.sort { $0.name < $1.name }


// MARK: Iterating
/// # Ways to Iterate Over Arrays

for number in numbers5 {
    print(number)
}

/// With index using enumerated().
for (index, number) in numbers3.enumerated() {
    print("\(index): \(number)")
}

/// forEach - can't use break/continue.
numbers3.forEach { print($0) }

/// Reversed iteration - doesn't create new array.
for number in numbers3.reversed() {
    print(number)
}


// MARK: - Dictionary - Key-Value Pairs
// ===========================================================================
/// # Dictionary: Fast Key-Based Lookup
///
/// Dictionaries store key-value pairs with O(1) lookup.
/// Keys must be Hashable. Order is NOT guaranteed.


// MARK: Creation
/// Empty dictionary - type must be specified.
var scores: [String: Int] = [:]
var scores2 = [String: Int]()

/// Dictionary with initial values.
var scores3 = ["Aakash": 95, "Bob": 90, "Charlie": 85]


// MARK: Accessing Values
/// # Dictionary Access Always Returns Optional
///
/// Unlike arrays, accessing a missing key returns nil, not a crash.

let aakashScore = scores3["Aakash"]    // Optional(95)
let unknownScore = scores3["Unknown"]  // nil

/// Provide default value for missing keys.
let score = scores3["Unknown", default: 0]
print(score)  // 0


// MARK: Adding and Updating
/// Add or update using subscript.
scores3["David"] = 83    // Add new entry
scores3["Aakash"] = 98   // Update existing entry

/// updateValue returns the OLD value (useful for tracking changes).
let oldValue = scores3.updateValue(99, forKey: "Aakash")
print(oldValue as Any)  // Optional(98)


// MARK: Removing
/// Set to nil or use removeValue.
scores3["Bob"] = nil
let removed = scores3.removeValue(forKey: "Charlie")
print(removed as Any)  // Optional(85)


// MARK: Checking
/// isEmpty and count are O(1) operations.
print(scores3.isEmpty)
print(scores3.count)


// MARK: Iterating Dictionaries
/// # Iterating Key-Value Pairs
///
/// Order is NOT guaranteed when iterating dictionaries!

for (name, score) in scores3 {
    print("\(name): \(score)")
}

/// Iterate just keys.
for name in scores3.keys {
    print(name)
}

/// Iterate just values.
for score in scores3.values {
    print(score)
}

/// Get all keys/values as arrays.
let allNames = Array(scores3.keys)
let allScores = Array(scores3.values)
print(allNames)
print(allScores)


// MARK: Transforming Dictionaries
/// mapValues transforms values, keeping keys.
let doubled2 = scores3.mapValues { $0 * 2 }
print(doubled2)

/// Filter by value.
let highScores = scores3.filter { $0.value >= 90 }
print(highScores)


// MARK: Merging Dictionaries
/// # Combining Dictionaries
///
/// merge() combines dictionaries with conflict resolution.

var dict1 = ["a": 1, "b": 2]
let dict2 = ["c": 3, "d": 4]

/// Keep new values on conflict.
dict1.merge(dict2) { current, new in new }
print(dict1)  // ["a": 1, "b": 2, "c": 3, "d": 4]

/// Keep current values on conflict.
dict1.merge(dict2) { current, _ in current }
print(dict1)


// MARK: Grouping
/// # Creating Dictionary by Grouping Array Elements
///
/// Incredibly useful for categorizing data.

let words = ["apple", "banana", "apricot", "blueberry", "avocado"]
let grouped = Dictionary(grouping: words) { $0.first! }
print(grouped)  // ["a": ["apple", "apricot", "avocado"], "b": ["banana", "blueberry"]]


// MARK: - Set - Unique Unordered Collection
// ===========================================================================
/// # Set: Fast Unique Value Storage
///
/// Sets store unique values with O(1) membership testing.
/// Perfect for removing duplicates and checking existence.


// MARK: Creation
/// Empty set - type must be specified.
var uniqueNumbers: Set<Int> = []
var uniqueNumbers2 = Set<Int>()

/// Set automatically removes duplicates!
var uniqueNumbers3: Set = [1, 2, 3, 3, 3]
print(uniqueNumbers3)  // {1, 2, 3}


// MARK: Adding to Sets
/// # Insert Returns Information About the Operation
///
/// insert() returns a tuple telling you if the element was actually added.

let insertResult = uniqueNumbers3.insert(4)
print(insertResult)  // (inserted: true, memberAfterInsert: 4)

let duplicateResult = uniqueNumbers3.insert(3)
print(duplicateResult)  // (inserted: false, memberAfterInsert: 3)


// MARK: Removing from Sets
/// Remove returns the element if it existed.
let removedElement = uniqueNumbers3.remove(2)
print(removedElement as Any)  // Optional(2)

let notFound = uniqueNumbers3.remove(10)
print(notFound as Any)  // nil


// MARK: Membership Testing
/// # The Killer Feature: O(1) Contains
///
/// This is why you use Set - membership testing is instant!

print(uniqueNumbers3.contains(3))  // true - O(1)!
print(uniqueNumbers3.isEmpty)
print(uniqueNumbers3.count)


// MARK: Set Operations
/// # Mathematical Set Operations
///
/// These operations are incredibly powerful for comparing collections.

let setA: Set = [1, 2, 3, 4, 5]
let setB: Set = [4, 5, 6, 7, 8]

/// Union: All elements from both sets.
print(setA.union(setB))  // {1, 2, 3, 4, 5, 6, 7, 8}

/// Intersection: Elements in BOTH sets.
print(setA.intersection(setB))  // {4, 5}

/// Subtracting: Elements in A but NOT in B.
print(setA.subtracting(setB))  // {1, 2, 3}

/// Symmetric Difference: Elements in one but NOT both.
print(setA.symmetricDifference(setB))  // {1, 2, 3, 6, 7, 8}


// MARK: Set Comparisons
/// # Subset and Superset Relationships

let small: Set = [1, 2]
let large: Set = [1, 2, 3, 4]

print(small.isSubset(of: large))      // true
print(large.isSuperset(of: small))    // true
print(small.isDisjoint(with: setB))   // true (no common elements)


// MARK: - Tuples - Lightweight Grouping
// ===========================================================================
/// # Tuples: Group Related Values
///
/// Tuples combine multiple values into one compound value.
/// Unlike arrays, each position can have a different type.
///
/// ## Use Cases:
/// - Returning multiple values from a function
/// - Temporary groupings
/// - Switch pattern matching


// MARK: Basic Tuples
/// Unnamed tuple - access by position.
let coordinates = (10, 20)
print(coordinates.0)  // 10
print(coordinates.1)  // 20


// MARK: Named Tuples
/// Named elements - more readable and self-documenting.
let person = (name: "Aakash", age: 28, city: "Mumbai")
print(person.name)  // "Aakash"
print(person.age)   // 28


// MARK: Decomposition
/// # Extracting Tuple Values
///
/// Decomposition creates separate variables from tuple elements.

let (name, age, city) = person
print(name)

/// Ignore elements with underscore.
let (onlyName, _, _) = person
print(onlyName)


// MARK: Function Returning Tuple
/// Returns both minimum and maximum values from an array.
///
/// Tuples are perfect for returning multiple related values
/// without creating a dedicated struct.
///
/// - Parameter array: The array to analyze.
/// - Returns: A tuple containing min and max, or nil if array is empty.
func minMax(array: [Int]) -> (min: Int, max: Int)? {
    guard let min = array.min(), let max = array.max() else {
        return nil
    }
    return (min, max)
}

if let result = minMax(array: [1, 5, 3, 9, 2]) {
    print("Min: \(result.min), Max: \(result.max)")
}


// MARK: Tuple Comparison
/// # Tuples Can Be Compared Element by Element
///
/// Comparison happens left to right until a difference is found.

print((1, "zebra") < (2, "apple"))   // true (1 < 2)
print((3, "apple") < (3, "bird"))   // true ("apple" < "bird")
