//
//  error_handling.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 05/12/25.
//

// =============================================================================
// MARK: - ERROR HANDLING: GRACEFUL FAILURE MANAGEMENT
// =============================================================================
//
// Swift provides robust error handling for dealing with recoverable errors.
// Unlike crashes (fatalError, force unwrap), errors can be caught and handled.
//
// Key Concepts:
// - `Error` protocol: Define custom error types
// - `throws`: Mark functions that can fail
// - `do-catch`: Handle errors with pattern matching
// - `try`, `try?`, `try!`: Different ways to call throwing functions
// - `Result` type: Encapsulate success or failure
// - `rethrows`: Propagate errors from closure parameters
//
// =============================================================================

// MARK: - Defining Custom Errors

/// Network-related errors that can occur during API calls.
///
/// Use enums with associated values to provide context about the error.
/// This allows pattern matching in catch blocks.
///
/// ## Cases
/// - `noConnection`: Device is offline
/// - `timeout`: Request took too long
/// - `serverError(code:)`: Server returned an error HTTP status
/// - `invalidURL`: The URL string was malformed
/// - `decodingFailed(underlying:)`: JSON/data parsing failed
enum NetworkError: Error {
    case noConnection
    case timeout
    case serverError(code: Int)
    case invalidURL
    case decodingFailed(underlying: Error)
}

/// User input validation errors with localized descriptions.
///
/// Conforming to `LocalizedError` provides user-facing error messages
/// through the `errorDescription` property.
///
/// ## Usage
/// ```swift
/// catch let error as ValidationError {
///     showAlert(error.errorDescription ?? "Unknown error")
/// }
/// ```
enum ValidationError: LocalizedError {
    case emptyField(name: String)
    case invalidEmail
    case passwordTooShort(minimum: Int)
    
    /// User-facing error description.
    var errorDescription: String? {
        switch self {
        case .emptyField(let name):
            return "\(name) cannot be empty"
        case .invalidEmail:
            return "Please enter a valid email address"
        case .passwordTooShort(let min):
            return "Password must be at least \(min) characters"
        }
    }
}


// MARK: - Throwing and Catching

// Helper function for example
func isConnected() -> Bool { true }

/// Fetches data from a URL string.
///
/// A `throws` function can propagate errors to its caller.
/// Use `guard` with `throw` for validation.
///
/// - Parameter url: The URL string to fetch from.
/// - Returns: The fetched data as a string.
/// - Throws: `NetworkError.invalidURL` if URL is empty,
///           `NetworkError.noConnection` if offline.
func fetchData(from url: String) throws -> String {
    guard !url.isEmpty else {
        throw NetworkError.invalidURL
    }
    
    guard isConnected() else {
        throw NetworkError.noConnection
    }
    
    // Simulate fetch
    return "Data"
}

// MARK: Catching Errors with Pattern Matching

/// Demonstrates do-catch with specific error handling.
///
/// Pattern match on error cases to handle each differently.
/// The bare `catch` handles any remaining errors.
func demonstrateCatching() {
    do {
        let data = try fetchData(from: "https://api.example.com")
        print("Got data: \(data.count) bytes")
    } catch NetworkError.invalidURL {
        print("The URL was invalid")
    } catch NetworkError.noConnection {
        print("No internet connection")
    } catch NetworkError.serverError(let code) {
        print("Server returned error: \(code)")
    } catch {
        // 'error' is automatically available
        print("Unexpected error: \(error)")
    }
}


// MARK: - try, try?, try!

/// Demonstrates `try` - must be in do-catch or throwing function.
///
/// Regular `try` propagates the error to the caller.
/// - Throws: Any error from `fetchData`.
func processData() throws {
    let data = try fetchData(from: "url")
    print(data)
}

/// Demonstrates `try?` - converts to optional.
///
/// Returns nil on error, useful when you don't care about the specific error.
let maybeData = try? fetchData(from: "url")  // String?
if let data = maybeData {
    print("Got data: \(data)")
}

// try! - crashes on error
// Only use when you KNOW it won't fail (e.g., bundled resources)
// let definitelyData = try! fetchData(from: "https://valid.url")

/// Demonstrates combining `try?` with nil coalescing.
///
/// Provides a default value when the operation fails.
let dataWithDefault = (try? fetchData(from: "url")) ?? "Default"


// MARK: - Rethrowing Functions

/// Performs an action multiple times, rethrowing if the closure throws.
///
/// A `rethrows` function only throws if its closure parameter throws.
/// This allows calling without `try` when the closure doesn't throw.
///
/// ## Example
/// ```swift
/// // No try needed - closure doesn't throw
/// let numbers = perform(times: 3) { Int.random(in: 1...10) }
///
/// // try needed - closure throws
/// let data = try perform(times: 3) { try fetchData(from: "url") }
/// ```
///
/// - Parameters:
///   - times: Number of times to execute the action.
///   - action: The closure to execute.
/// - Returns: Array of results from each execution.
/// - Throws: Any error thrown by the action closure.
func perform<T>(times: Int, action: () throws -> T) rethrows -> [T] {
    var results: [T] = []
    for _ in 0..<times {
        results.append(try action())
    }
    
    return results
}

// Can call without try if closure doesn't throw
let numbers = perform(times: 3) { Int.random(in: 1...10) }
print(numbers)


// MARK: - defer with Error Handling

// Helper stubs for example
func openFile(_ path: String) throws -> Int { return 1 }
func closeFile(_ handle: Int) { }
func readData(from handle: Int) throws -> Data { return Data() }
func processData(_ data: Data) throws { }

/// Processes a file with guaranteed cleanup using `defer`.
///
/// `defer` executes when the scope exits, whether normally or via throw.
/// Use for cleanup operations (closing files, releasing locks, etc.).
///
/// ## Execution Order
/// 1. Open file
/// 2. Set up defer block (doesn't execute yet)
/// 3. Read data (might throw)
/// 4. Process data (might throw)
/// 5. On exit (success or throw): defer block runs
///
/// - Parameter path: Path to the file to process.
/// - Throws: Any file operation error.
func processFile(path: String) throws {
    let file = try openFile(path)
    
    defer { closeFile(file) }  // Always runs, even if error thrown
    
    let data = try readData(from: file)
    
    try processData(data)
    
    // closeFile runs here on success, or on any throw above
}


// MARK: - Result Type

// User struct for Result example
struct User {
    let id: String
    let name: String
}

/// Fetches a user with callback-based Result type.
///
/// `Result` encapsulates either success or failure, useful for:
/// - Async callbacks where throws isn't available
/// - Storing the outcome of an operation
/// - Transforming success/failure with map/flatMap
///
/// ## Result Type
/// - `Success`: The value type on success (User)
/// - `Failure`: The error type on failure (NetworkError)
///
/// - Parameters:
///   - id: The user ID to fetch.
///   - completion: Callback with Result containing User or NetworkError.
func fetchUser(id: Int, completion: (Result<User, NetworkError>) -> Void) {
    if id <= 0 {
        completion(.failure(.invalidURL))
        return
    }
    
    // Simulate success
    let user = User(id: "\(id)", name: "Aakash")
    completion(.success(user))
}

// Using Result with switch
fetchUser(id: 1) { result in
    switch result {
    case .success(let user):
        print("Got user: \(user.name)")
    case .failure(let error):
        print("Error: \(error)")
    }
}


// MARK: - Result Transformation Methods

/// Demonstrates Result's functional methods.
///
/// Result provides useful methods for transformation:
/// - `map`: Transform success value
/// - `flatMap`: Transform success with another Result
/// - `get()`: Convert to throwing expression
func demonstrateResultMethods() {
    fetchUser(id: 1) { result in
        // map - transform success value
        let nameResult = result.map { $0.name }  // Result<String, NetworkError>
        print(nameResult)
        
        // Convert to throwing
        do {
            let user = try result.get()
            print(user)
        } catch {
            print(error)
        }
    }
}
