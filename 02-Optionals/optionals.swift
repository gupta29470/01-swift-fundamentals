//
//  optionals.swift
//
//  Created by Aakash Madhavlal Gupta on 25/11/25.
//
//  This file demonstrates Swift's Optional type system:
//  - Optional binding (if let, guard let)
//  - Nil coalescing operator (??)
//  - Force unwrapping and its dangers
//  - Optional chaining for nested access
//  - Map and flatMap for functional transformations
//

import Foundation


// MARK: - 1. Optional Binding (if let) - Safe, Common
// ===========================================================================
/// # Optional Binding with if let
///
/// Optional binding safely extracts a value from an optional. If the optional
/// contains a value, it's unwrapped and bound to a new constant. If nil, the
/// else branch (if present) executes.
///
/// ## Real-World Use Case:
/// Parsing user input - the conversion from String to Int might fail:
/// ```swift
/// let userInput = textField.text  // String?
/// if let age = Int(userInput ?? "") {
///     print("User is \(age) years old")
/// } else {
///     print("Please enter a valid number")
/// }
/// ```
///
/// ## Key Insight:
/// The unwrapped value only exists inside the if block's scope.

/// An optional string that might contain a numeric value.
/// In real apps, this could come from user input, network responses, etc.
let possibleNumber: String? = "123"

if let number = possibleNumber {
    print("Number is \(number)")  // number is String, NOT String?
} else {
    print("Number is nil")
}


// MARK: Multiple Optionals at Once
/// # Unwrapping Multiple Optionals Together
///
/// When you need all values to proceed, combine them with commas.
/// If ANY optional is nil, the entire condition fails.
///
/// ## Real-World Use Case:
/// User registration where all fields are required:
/// ```swift
/// if let email = emailField.text,
///    let password = passwordField.text,
///    let name = nameField.text {
///     createAccount(email: email, password: password, name: name)
/// }
/// ```

let name: String? = "Aakash"
let age: Int? = 26
let city: String? = "Mumbai"

// All three must be non-nil for the block to execute
if let name = name, let age = age, let city = city {
    print("Name is \(name), age is \(age), city is \(city)")
}


// MARK: With Conditions (Where Clause)
/// # Combining Optional Binding with Conditions
///
/// You can add boolean conditions after the optional binding.
/// Both the unwrap AND the condition must succeed.

if let age = age, age >= 18 {
    print("Adult: \(age) years old")
}


// MARK: Shorthand Syntax (Swift 5.7+)
/// # Modern Shorthand: if let name
///
/// When the unwrapped variable has the same name as the optional,
/// you can use the shorthand syntax introduced in Swift 5.7.
///
/// This reduces redundancy: `if let name = name` → `if let name`

if let name {
    print(name)  // Equivalent to: if let name = name
}


// MARK: - 2. Guard Let - Early Exit Pattern (Preferred in Functions)
// ===========================================================================
/// Validates and processes user data using guard statements.
///
/// Guard is the preferred pattern for function validation because:
/// 1. Unwrapped values are available for the REST of the function
/// 2. Reduces nesting - the "happy path" isn't indented
/// 3. Forces early exit - you can't forget to return on failure
/// 4. Makes the function's requirements clear at the top
///
/// ## Guard vs If Let:
/// - Use **guard** when you need the value for the rest of the function
/// - Use **if let** when you only need the value in a specific scope
///
/// ## Real-World Use Case:
/// API request validation before making network calls.
///
/// - Parameters:
///   - name: Optional user name, required for processing
///   - age: Optional age, must be non-negative if provided
///   - email: Optional email, must contain @ if provided
func processUser(name: String?, age: Int?, email: String?) {
    // Each guard unwraps and validates, exiting early on failure
    guard let name = name else {
        print("Name is required")
        return
    }
    
    guard let age = age, age >= 0 else {
        print("Age should be valid")
        return
    }
    
    guard let email = email, email.contains("@") else {
        print("Email is invalid")
        return
    }
    
    // All values are unwrapped and available here - no nesting!
    print("Processing \(name), \(age), \(email)")
    
    // Compare to the deeply nested if-let alternative:
    // if let name = name {
    //     if let age = age, age >= 0 {
    //         if let email = email, email.contains("@") {
    //             print("Processing...")
    //         }
    //     }
    // }
}


// MARK: - 3. Nil Coalescing (??) - Default Values
// ===========================================================================
/// # Nil Coalescing Operator: Providing Defaults
///
/// The ?? operator returns the left side if it has a value,
/// otherwise returns the right side (the default).
///
/// ## Syntax:
/// ```swift
/// let result = optional ?? defaultValue
/// ```
///
/// ## Key Feature: Lazy Evaluation
/// The right side is only evaluated if the left side is nil.
/// This means expensive operations aren't wasted.

let input: String? = nil
let value = input ?? "default"  // "default"


// MARK: Chaining Nil Coalescing
/// # Multiple Fallbacks with Chained ??
///
/// You can chain multiple ?? operators to try several options
/// before falling back to a final default.

let first: String? = nil
let second: String? = nil
let third: String? = "found"

/// Tries first, then second, then third, finally falls back to "none"
let result = first ?? second ?? third ?? "none"
print(result)  // "found"


// MARK: Lazy Evaluation
/// Demonstrates that the right side of ?? is lazily evaluated.
///
/// The function is only called if the optional is nil.
/// This is important for expensive operations or side effects.
///
/// - Returns: A computed default value (with side effect for demonstration)
func expensiveDefault() -> String {
    print("Computing...")  // This prints only if called
    return "computed"
}

/// If name has a value, expensiveDefault() is NEVER called.
let finalName = name ?? expensiveDefault()
print(finalName)  // "Aakash" - "Computing..." was NOT printed


// MARK: - 4. Force Unwrap (!) - Use Sparingly
// ===========================================================================
/// # Force Unwrapping: The Dangerous Shortcut
///
/// Force unwrapping (!) directly accesses an optional's value.
/// If the optional is nil, your app CRASHES.
///
/// ## When It's Acceptable:
/// 1. You just assigned a non-nil value and know it's there
/// 2. @IBOutlet properties (guaranteed by Interface Builder)
/// 3. Failing indicates a programmer error that should crash
///
/// ## When to Avoid:
/// - User input (users can enter anything)
/// - Network responses (servers can return unexpected data)
/// - Any value from external sources
///
/// ## Rule of Thumb:
/// If you need to add a comment explaining why force unwrap is safe,
/// consider using if let or guard let instead.

let definitelyHasValue: String? = "value"
let unwrapped = definitelyHasValue!  // Safe here - we just set it

/// Processes data after a nil check, demonstrating safe force unwrap.
///
/// Note: Even after checking != nil, using guard let is cleaner.
///
/// - Parameter data: Optional data to process
func processNilData(data: String?) {
    guard data != nil else {
        return
    }
    
    // Force unwrap is "safe" here because we checked above
    // But guard let data = data is cleaner!
    print(data!)
}


// MARK: - 5. Optional Chaining - Navigate Nested Optionals
// ===========================================================================
/// # Optional Chaining: Elegant Nested Access
///
/// Optional chaining lets you access properties and methods of an optional
/// without explicitly unwrapping at each level. If any link is nil, the
/// entire chain returns nil.
///
/// ## Syntax:
/// ```swift
/// let value = object?.property?.method()  // Returns optional
/// ```
///
/// ## Key Insight:
/// The result of an optional chain is ALWAYS optional, even if the
/// final property is non-optional.

/// Represents a street address with optional components.
struct Address {
    var street: String
    var city: String
    var zipCode: String?  // Not all addresses have zip codes
}

/// Represents a company with an optional address.
struct Company {
    var name: String
    var address: Address?  // Company might not have registered address
}

/// Represents a person who may or may not work at a company.
///
/// This nested structure demonstrates when optional chaining shines -
/// accessing deeply nested optional properties.
struct Person {
    var name: String
    var company: Company?
}

let person = Person(name: "Aakash", company: Company(
    name: "Tech Corp",
    address: Address(
        street: "123 Main", city: "Nagpur", zipCode: "440001"
    )
))

// MARK: Accessing Nested Optionals
/// Without optional chaining, you'd need nested if-lets.
/// With optional chaining, it's a single elegant expression.

/// Returns String? - nil if ANY link in the chain is nil
print(person.company?.address?.zipCode)  // Optional("440001")
print(person.company?.address?.city)     // Optional("Nagpur")

/// Can call methods on optional chain results
print("\(String(describing: person.company?.address?.city.uppercased()))")  // Optional("NAGPUR")


// MARK: Assigning Through Optional Chain
/// You can even assign values through optional chains.
/// The assignment only happens if the entire chain is non-nil.

var mutablePerson = person
mutablePerson.company?.address?.zipCode = "440002"


// MARK: - 6. Implicitly Unwrapped Optionals (String!) - Special Case
// ===========================================================================
/// # Implicitly Unwrapped Optionals
///
/// Declared with ! instead of ?, these optionals are automatically
/// unwrapped when accessed. They're still optionals - they CAN be nil.
///
/// ## Common Use Cases:
/// - @IBOutlet properties (set by Interface Builder before use)
/// - Two-phase initialization patterns
/// - Properties that are nil only briefly during setup
///
/// ## Warning:
/// Still crashes if accessed when nil! Use only when you're certain
/// the value will be set before any access.
///
/// ## When NOT to Use:
/// - For any value that might legitimately be nil during normal use
/// - For values from user input or external sources

/// An implicitly unwrapped optional that we're certain will have a value.
var assumedString: String! = "assumedString"

/// Can assign to non-optional without explicit unwrapping.
/// But if assumedString were nil, this would crash!
var regularString: String = assumedString


// MARK: - 7. Optional Map and FlatMap - Functional Approach
// ===========================================================================
/// # Transforming Optionals: map and flatMap
///
/// These functional methods let you transform optional values without
/// explicit unwrapping, leading to more concise and expressive code.
///
/// ## map vs flatMap:
/// - **map**: Transforms the value, wrapping result in Optional
/// - **flatMap**: Transforms to Optional and flattens (avoids Optional<Optional<T>>)

let possibleNumber_2: String? = "142"


// MARK: Map Creates Nested Optionals
/// When the transform itself returns an optional, map creates double optionals.
/// Int($0) returns Int?, so map gives us Int?? (Optional<Optional<Int>>)

let doubled = possibleNumber_2.map { Int($0) }  // Type: Int??
print(doubled)  // Optional(Optional(142))


// MARK: FlatMap Flattens the Result
/// flatMap automatically unwraps one level of optional, giving us Int?
/// This is the preferred approach when your transform returns optional.

let flatParsed = possibleNumber_2.flatMap { Int($0) }  // Type: Int?
print(flatParsed)  // Optional(142)


// MARK: Practical Example
/// A user model demonstrating real-world optional handling.
struct User {
    var id: Int
    var email: String?
}

let user: User? = User(id: 1, email: "test@gmail.com")

/// Using optional chaining to access nested optional properties.
/// This is equivalent to user.flatMap { $0.email }.map { $0.count }
let emailLength = user?.email?.count
print(emailLength)  // Optional(14)


// MARK: FlatMap for Chaining Optional-Returning Operations
/// When chaining functions that each return optionals, flatMap prevents
/// the dreaded pyramid of nested optionals.

/// Simulates fetching a user that might not exist.
/// - Parameter id: The user ID to fetch
/// - Returns: User if found, nil otherwise
func fetchUser(id: Int) -> User? {
    User(id: 1, email: "test@gmail.com")
}

/// Extracts email from a user.
/// - Parameter user: The user to get email from
/// - Returns: Email if set, nil otherwise
func fetchEmail(user: User) -> String? {
    user.email
}

print(fetchUser(id: 1))  // Optional(User(...))

/// Without flatMap: fetchUser(id: 1).map { fetchEmail(user: $0) } → String??
/// With flatMap: Returns String? directly
let email = fetchUser(id: 1).flatMap { fetchEmail(user: $0) }
print(email)  // Optional("test@gmail.com")
