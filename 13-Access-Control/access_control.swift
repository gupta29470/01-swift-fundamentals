//
//  access_control.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 08/12/25.
//

import Foundation

// =============================================================================
// MARK: - ACCESS CONTROL: ENCAPSULATION AND API DESIGN
// =============================================================================
//
// Philosophy: Access control restricts access to parts of your code from code
// in other source files and modules. This enables encapsulation - hiding
// implementation details and exposing only what's necessary.
//
// Understanding Modules and Source Files:
// - MODULE: A single unit of code distribution (framework, app, package)
// - SOURCE FILE: A single .swift file within a module
//
// The 5 Access Levels (Most to Least Restrictive):
// 1. private    - Same declaration + extensions in same file
// 2. fileprivate - Same source file only
// 3. internal   - Same module (DEFAULT)
// 4. public     - Other modules (can't subclass/override)
// 5. open       - Other modules (CAN subclass/override)
//
// =============================================================================


// MARK: - 1. private - Most Restrictive

/// A bank account demonstrating `private` access control.
///
/// `private` members are only accessible within:
/// - The enclosing declaration
/// - Extensions of that declaration IN THE SAME FILE
///
/// ## Why Use private
/// - Protect internal state from external modification
/// - Hide implementation details
/// - Prevent misuse of internal methods
///
/// ## Example
/// ```swift
/// let account = BankAccount(accountNumber: "12345")
/// // account.balance      // ❌ Error - private
/// // account.validateTransaction(100)  // ❌ Error - private
/// account.withdraw(50)    // ✅ Public interface
/// ```
class BankAccount {
    /// Private balance - external code cannot directly modify.
    private var balance: Double = 0
    
    /// Private account number - immutable and hidden.
    private let accountNumber: String
    
    init(accountNumber: String) {
        self.accountNumber = accountNumber
    }
    
    /// Private validation - implementation detail.
    private func validateTransaction(_ amount: Double) -> Bool {
        return amount > 0 && amount <= balance
    }
    
    /// Public interface for withdrawals.
    /// - Parameter amount: The amount to withdraw.
    /// - Returns: True if withdrawal succeeded.
    func withdraw(_ amount: Double) -> Bool {
        guard validateTransaction(amount) else {
            return false
        }
        
        balance -= amount
        
        return true
    }
}


/// Extension in SAME FILE can access private members.
///
/// This is useful for organizing code while maintaining encapsulation.
extension BankAccount {
    /// Deposits money into the account.
    /// - Parameter amount: The amount to deposit.
    func deposit(_ amount: Double) {
        guard amount > 0 else { return }
        
        balance += amount // ✅ Works - same file
    }
}


// In DIFFERENT FILE, this would fail:
// extension BankAccount {
//     func checkBalance() {
//         print(balance)  // ❌ Error! private not accessible
//     }
// }


// MARK: - 2. fileprivate - File-Level Restriction

/// A helper class only visible within this file.
///
/// `fileprivate` makes the type accessible anywhere in the same source file,
/// but invisible to other files - even in the same module.
///
/// ## Use Cases
/// - Helper types used by multiple classes in one file
/// - Implementation details shared between related types
/// - Organizing related functionality in a single file
fileprivate class InternalHelper {
    fileprivate var data: String = ""
    
    fileprivate func process() {
        print("Processing...")
    }
}

/// A class that uses the fileprivate helper.
///
/// Can access `InternalHelper` because it's in the same file.
class MainClass {
    private let helper = InternalHelper()
    
    func doWork() {
        helper.data = "test"     // ✅ Works - same file
        helper.process()         // ✅ Works - same file
    }
}

// Different file cannot see InternalHelper at all


// MARK: - 3. internal - Default Level

/// A user manager with internal (default) access.
///
/// `internal` is the default when you don't specify an access level.
/// Internal members are accessible anywhere within the same MODULE.
///
/// ## Scope
/// - Accessible from any file in your app/framework
/// - NOT accessible from other modules that import yours
///
/// ## When to Use
/// - Most of your app's implementation code
/// - Types and methods used across your module
class UserManager {  // Implicitly internal
    var users: [String] = []  // Implicitly internal
    
    /// Adds a user to the list.
    func addUser(_ name: String) {  // Implicitly internal
        users.append(name)
    }
}
// Any file in your app can access UserManager
// But if you make this a framework, other apps importing it cannot


// MARK: - 4. public - Cross-Module Access (Limited)

/// A network client with public API.
///
/// `public` makes types and members accessible from other modules, but:
/// - Classes CANNOT be subclassed outside the module
/// - Members CANNOT be overridden outside the module
///
/// ## Use Cases
/// - Framework APIs that should be used but not extended
/// - Library types where you control the implementation
/// - Stable interfaces you don't want others to modify
///
/// ## Example from Another Module
/// ```swift
/// import YourFramework
/// let client = NetworkClient(baseUrl: "https://api.com")  // ✅
/// class MyClient: NetworkClient { }  // ❌ Cannot subclass
/// ```
public class NetworkClient {
    public var baseUrl: String
    public var timeout: TimeInterval
    
    public init(baseUrl: String, timeout: TimeInterval = 30) {
        self.baseUrl = baseUrl
        self.timeout = timeout
    }
    
    /// Public method accessible from other modules.
    public func fetch(endpoint: String) async throws -> String {
        // Implementation
        return ""
    }
    
    /// Internal helper - not accessible outside module.
    func buildRequest(endpoint: String) -> URLRequest {
        return URLRequest(url: URL(string: baseUrl + endpoint)!)
    }
}


// MARK: - 5. open - Most Permissive (Classes Only)

/// A base view controller designed for subclassing.
///
/// `open` is the most permissive level, allowing:
/// - Access from other modules
/// - Subclassing from other modules
/// - Overriding members from other modules
///
/// ## Use Cases
/// - Framework base classes meant to be customized
/// - Plugin architectures
/// - Template method patterns
///
/// ## Member Access Comparison
/// - `open`: Can be overridden anywhere
/// - `public`: Visible but can't be overridden outside module
/// - `final`: Cannot be overridden anywhere
open class BaseViewController {
    open var title: String = ""
    
    public init() {}
    
    /// Open method - can be overridden in other modules.
    open func viewDidLoad() {
        print("Base viewDidLoad")
    }
    
    /// Public method - visible but cannot be overridden outside module.
    public func commonSetup() {
        print("Common setup")
    }
    
    /// Final method - cannot be overridden anywhere.
    public final func criticalSetup() {
        print("Critical - don't change this")
    }
}

/// A subclass demonstrating open inheritance.
open class MyViewController: BaseViewController {
    open override func viewDidLoad() {  // ✅ Works - open
        super.viewDidLoad()
    }
    
    // override func commonSetup() { }  // ❌ Error - public not open
}


// MARK: - Access Control Rules

// Rule 1: A type's access level affects its members' default level
private class PrivateClass {
    var property: String = "" // Implicitly private (not internal!)
    func method() {}           // Implicitly private
}

public class PublicClass {
    var property: String = ""  // Implicitly internal (NOT public!)
    func method() {}           // Implicitly internal
    
    public var publicProperty: String = ""  // Must explicitly mark public
}


// Rule 2: Member cannot be MORE accessible than its type
private class Helper {
    // public var data: String = "" // ❌ Error! public > private
    var data: String = ""
}


// Rule 3: Function access depends on parameters and return type
private struct PrivateStruct {}

// func makePrivate() -> PrivateStruct  // ❌ Error if function is internal
private func makePrivate() -> PrivateStruct { // ✅ Must be private
    return PrivateStruct()
}


// Rule 4: Tuple access is the most restrictive of its elements
private struct A {}
internal struct B {}
// var tuple: (A, B)  // Implicitly private (most restrictive)


// MARK: - Rule 5: Getters and Setters with Different Access

/// A string that tracks edit count with asymmetric access.
///
/// Use `private(set)` or `fileprivate(set)` to make a property:
/// - Readable at one access level
/// - Writable at a more restrictive level
///
/// ## Syntax
/// - `public private(set)`: Public read, private write
/// - `internal fileprivate(set)`: Internal read, fileprivate write
public struct TrackedString {
    /// Public read, private write - tracks edits internally.
    public private(set) var numberOfEdits = 0
    
    public var value: String = "" {
        didSet {
            numberOfEdits += 1
        }
    }
    
    public init() {}
}

var tracked = TrackedString()
tracked.value = "Hello"
print(tracked.numberOfEdits)  // ✅ Can read: 1
// tracked.numberOfEdits = 10  // ❌ Cannot write


// MARK: - Rule 6: Initializers

public class MyClass {
    // Required init must be as accessible as the class
    public required init() {}
    
    // Convenience init can be less accessible
    internal convenience init(value: Int) {
        self.init()
    }
}


// MARK: - Practical Pattern 1: Encapsulated State Machine

/// A download manager with controlled state transitions.
///
/// External code can READ state but not SET it directly.
/// State changes only happen through the public methods.
public class DownloadManager {
    /// Public read, private write state properties.
    public private(set) var state: DownloadState = .idle
    public private(set) var progress: Double = 0
    public private(set) var error: Error?
    
    public enum DownloadState {
        case idle, downloading, paused, completed, failed
    }
    
    /// Starts a download - the only way to enter downloading state.
    public func start(url: URL) {
        state = .downloading
        // Begin download...
    }
    
    /// Pauses the current download.
    public func pause() {
        guard state == .downloading else { return }
        state = .paused
    }
    
    /// Resumes a paused download.
    public func resume() {
        guard state == .paused else { return }
        state = .downloading
    }
    
    /// Private helper - only internal code can update progress.
    private func updateProgress(_ value: Double) {
        progress = value
        if progress >= 1.0 {
            state = .completed
        }
    }
}


// MARK: - Practical Pattern 2: Factory with Hidden Implementation

/// A public protocol for data parsers.
public protocol DataParser {
    func parse(_ data: String) throws -> [String: Any]
}

/// Supported data formats.
public enum DataFormat {
    case json, xml
}

/// Public factory function - creates parsers without exposing implementations.
///
/// Users only see the `DataParser` protocol, not the concrete types.
/// This allows changing implementations without breaking client code.
public func createParser(for format: DataFormat) -> DataParser {
    switch format {
    case .json:
        return JSONDataParser()
    case .xml:
        return XMLDataParser()
    }
}

/// Private JSON parser implementation.
private class JSONDataParser: DataParser {
    func parse(_ data: String) throws -> [String: Any] {
        return [:]
    }
}

/// Private XML parser implementation.
private class XMLDataParser: DataParser {
    func parse(_ data: String) throws -> [String: Any] {
        return [:]
    }
}


// MARK: - Practical Pattern 3: Internal Testing Hooks

/// An analytics manager with internal testing access.
///
/// Public interface for production use, internal access for unit tests.
public class AnalyticsManager {
    public static let shared = AnalyticsManager()
    
    private var events: [String] = []
    
    private init() {}
    
    /// Public tracking method.
    public func track(_ event: String) {
        events.append(event)
        sendToServer(event)
    }
    
    private func sendToServer(_ event: String) {
        // Network call
    }
    
    /// Internal access for unit tests within same module.
    internal var trackedEvents: [String] { events }
    internal func clearEvents() { events.removeAll() }
}


// MARK: - Practical Pattern 4: Protocol with Internal Requirements

/// A public validation protocol.
public protocol Validator {
    func validate(_ input: String) -> Bool
}

/// Internal-only extension adds requirements visible only within module.
internal extension Validator {
    func detailedValidation(_ input: String) -> ValidationResult {
        return ValidationResult(isValid: validate(input), errors: [])
    }
}

internal struct ValidationResult {
    let isValid: Bool
    let errors: [String]
}


// MARK: - Best Practices

/// A user service following access control best practices.
///
/// ## Best Practices
/// 1. Start restrictive, open up as needed (private → fileprivate → internal)
/// 2. Use `private(set)` for read-only external access
/// 3. Use `fileprivate` for related types in same file
/// 4. Mark types `final` when not designed for inheritance
/// 5. Document why something is public
class UserService {
    // Start everything private
    private var cache: [String: User] = [:]
    private let networkClient: NetworkClient
    
    // Only expose what's needed
    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }
    
    func fetchUser(id: String) async throws -> User {
        if let cached = cache[id] {
            return cached
        }
        
        let user = try await loadFromNetwork(id: id)
        cache[id] = user
        return user
    }
    
    private func loadFromNetwork(id: String) async throws -> User {
        return User(id: id, name: "")
    }
}

struct User {
    let id: String
    var name: String
    
    init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}


// MARK: - File-Level Organization with fileprivate

/// Private request builder - only used in this file.
fileprivate struct RequestBuilder {
    // Only used by classes in this file
}

/// Private response parser - only used in this file.
fileprivate struct ResponseParser {
    // Only used by classes in this file
}

/// Public API client using private helpers.
class APIClient {
    private let requestBuilder = RequestBuilder()
    private let responseParser = ResponseParser()
    
    /// Public interface for making requests.
    func request(_ endpoint: String) async throws -> User {
        User(id: "1", name: "1")
    }
}


// MARK: - Final Classes

/// A secure storage class that cannot be subclassed.
///
/// Use `final` to:
/// - Prevent inheritance when not designed for it
/// - Enable compiler optimizations
/// - Ensure security guarantees aren't bypassed
public final class SecureStorage {
    // Cannot be subclassed - ensures security guarantees
}

/// App-wide configuration singleton.
///
/// - Note: Thread-safe. Can be accessed from any queue.
public final class AppConfig {
    public static let shared = AppConfig()
    private init() {}
}
