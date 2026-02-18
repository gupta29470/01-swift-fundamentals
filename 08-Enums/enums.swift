//
//  enums.swift
//
//  Created by Aakash Madhavlal Gupta on 02/12/25.
//
//  This file demonstrates Swift's powerful enum features:
//  - Basic enums and raw values
//  - Associated values (discriminated unions)
//  - Methods and computed properties
//  - CaseIterable protocol
//  - Recursive enums
//

import Foundation


// MARK: - Swift's Powerful Enums
// ===========================================================================
/// # Enums: More Than Just Named Constants
///
/// Swift enums are first-class types that can have:
/// - Associated values (different data per case)
/// - Raw values (underlying representation)
/// - Methods and computed properties
/// - Protocol conformance


// MARK: - Basic Enums
// ===========================================================================
/// A simple direction enum with four cases.
enum Direction {
    case north
    case south
    case east
    case west
}

/// Compact form - all cases on one line.
enum Direction2 {
    case north, south, east, west
}

var heading = Direction.north
heading = .south  // Type already known, can omit enum name

/// Switch on enums must be exhaustive.
switch heading {
case .north:
    print("Going north")
case .south:
    print("Going south")
case .east:
    print("Going east")
case .west:
    print("Going west")
}


// MARK: - Raw Values
// ===========================================================================
/// # Raw Values: Underlying Representations
///
/// Raw values give each case a fixed underlying value.
/// All cases must have the same raw value type.

/// Planets with String raw values.
///
/// Raw values are accessed via `.rawValue` property.
enum Planet: String {
    case mercury = "Mercury"
    case venus = "Venus"
    case earth = "Earth"
    case mars = "Mars"
}

print(Planet.earth.rawValue)  // "Earth"


// MARK: Auto-Generated String Raw Values
/// When you don't specify, String enums use the case name as raw value.
enum Compass: String {
    case north, south, east, west
}

print(Compass.north.rawValue)  // "north" (auto-generated from case name)


// MARK: Integer Raw Values
/// Integers auto-increment from the first specified value.
enum StatusCode: Int {
    case ok = 200
    case created = 201
    case badRequest = 400
    case notFound = 404
    case serverError = 500
}

print(StatusCode.ok.rawValue)  // 200


// MARK: Initializing from Raw Value
/// Creating enum from raw value returns Optional (might not match any case).
let status = StatusCode(rawValue: 404)  // Optional(StatusCode.notFound)
let invalid = StatusCode(rawValue: 999) // nil


// MARK: - Associated Values (Discriminated Unions)
// ===========================================================================
/// # Associated Values: Different Data Per Case
///
/// This is where Swift enums really shine. Each case can hold
/// DIFFERENT types and amounts of data.

/// Network result with associated values for each case.
///
/// Unlike raw values, associated values:
/// - Can be different types for each case
/// - Are set at runtime (not compile time)
/// - Can have labels for clarity
enum NetworkResult {
    case success(data: [Int], statusCode: Int)
    case failure(error: Error)
    case loading(progress: Double)
}

let result = NetworkResult.success(data: [1, 2, 3, 4, 5], statusCode: 200)

/// Extract associated values using pattern matching.
switch result {
case .success(let data, let statusCode):
    print("Got \(data.count) items with status \(statusCode)")
case .failure(let error):
    print("Error: \(error)")
case .loading(let progress):
    print("Loading: \(Int(progress * 100))%")
}


// MARK: Complex Example - Media Items
/// A media item enum demonstrating varied associated values.
enum MediaItem {
    case photo(width: Double, height: Double, format: String)
    case video(duration: Int, resolution: String, codec: String)
    case audio(duration: Int, bitrate: Int)
}

let items: [MediaItem] = [
    .photo(width: 1920, height: 1080, format: "JPEG"),
    .video(duration: 120, resolution: "4K", codec: "H.264"),
    .audio(duration: 180, bitrate: 320)
]

/// Iterate and pattern match on each media type.
for item in items {
    switch item {
    case .photo(let width, let height, let format):
        print("Photo: \(Int(width))x\(Int(height)) \(format)")
    case .video(let duration, let resolution, _):
        print("Video: \(duration)s at \(resolution)")
    case .audio(let duration, let bitrate):
        print("Audio: \(duration)s at \(bitrate)kbps")
    }
}


// MARK: - Enum Methods and Computed Properties
// ===========================================================================
/// # Enums with Behavior
///
/// Swift enums can have methods and computed properties,
/// making them much more powerful than in other languages.

/// Traffic light with computed properties and mutating method.
enum TrafficLight {
    case red, yellow, green
    
    /// The wait time in seconds for this light.
    var waitTime: Int {
        switch self {
        case .red: return 40
        case .yellow: return 5
        case .green: return 45
        }
    }
    
    /// The hex color code for this light.
    var color: String {
        switch self {
        case .red: return "#FF0000"
        case .yellow: return "#FFFF00"
        case .green: return "#00FF00"
        }
    }
    
    /// Advances to the next light in the sequence.
    ///
    /// Must be `mutating` because we're changing self.
    mutating func next() {
        switch self {
        case .red: self = .green
        case .yellow: self = .red
        case .green: self = .yellow
        }
    }
    
    /// All traffic light values.
    static var all: [TrafficLight] {
        [.red, .yellow, .green]
    }
}

var light = TrafficLight.red
print(light.waitTime)  // 40
light.next()
print(light)  // green


// MARK: - CaseIterable
// ===========================================================================
/// # Auto-Generated allCases Array
///
/// Conforming to CaseIterable gives you a static `allCases` property
/// containing all enum cases. Great for populating pickers and menus.

/// Beverage options that can be iterated.
enum Beverage: CaseIterable {
    case coffee, tea, juice, water
}

// Auto-generated allCases property
for drink in Beverage.allCases {
    print(drink)
}

print("There are \(Beverage.allCases.count) beverages")


// MARK: - Recursive Enums
// ===========================================================================
/// # Enums That Reference Themselves
///
/// Use `indirect` for recursive data structures like expression trees.
/// Swift stores the associated values by reference to allow recursion.

/// Arithmetic expression tree using recursive enum.
///
/// The `indirect` keyword tells Swift to store associated values
/// as references, enabling the recursive structure.
indirect enum ArithmeticExpression {
    case number(Int)
    case addition(ArithmeticExpression, ArithmeticExpression)
    case multiplication(ArithmeticExpression, ArithmeticExpression)
}

// Build: (5 + 4) * 2
let five = ArithmeticExpression.number(5)
let four = ArithmeticExpression.number(4)
let sum = ArithmeticExpression.addition(five, four)
let two = ArithmeticExpression.number(2)
let product = ArithmeticExpression.multiplication(sum, two)

/// Recursively evaluates an arithmetic expression.
///
/// - Parameter expression: The expression to evaluate.
/// - Returns: The integer result of the expression.
func evaluate(_ expression: ArithmeticExpression) -> Int {
    switch expression {
    case .number(let value):
        return value
    case .addition(let left, let right):
        return evaluate(left) + evaluate(right)
    case .multiplication(let left, let right):
        return evaluate(left) * evaluate(right)
    }
}

print(evaluate(product))  // 18 = (5 + 4) * 2
