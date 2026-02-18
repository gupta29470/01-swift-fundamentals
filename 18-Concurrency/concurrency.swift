//
//  concurrency.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 25/12/25.
//

// =============================================================================
// MARK: - SWIFT CONCURRENCY: MODERN ASYNC PROGRAMMING
// =============================================================================
//
// Philosophy: Swift's modern concurrency model (introduced in Swift 5.5)
// provides structured, safe concurrent programming with async/await, actors,
// and tasks. It's designed to prevent common concurrency bugs at compile time.
//
// Key Concepts:
// - async/await: Linear code that can suspend and resume
// - Task: Entry point to async code from synchronous context
// - TaskGroup: Dynamic parallel execution
// - Actor: Thread-safe shared state
// - @MainActor: UI thread safety
// - Sendable: Data safety across concurrency boundaries
// - AsyncSequence: Async iteration
// - Continuations: Bridge callback-based APIs
//
// =============================================================================

import Foundation

// MARK: - Helper Types for Examples

struct User: Codable, Sendable {
    let id: String
    var name: String
}

struct Post: Codable, Sendable {
    let id: String
    let userId: String
}

struct Comment: Codable, Sendable {
    let id: String
    let postId: String
}

struct ProcessedData {}
struct ProcessedUser {}
struct Item: Sendable {}
struct ProcessedItem: Sendable {}
struct SearchResult {}

enum NetworkError: Error {
    case noData
    case invalidURL
}

enum ImageError: Error {
    case invalidData
}

enum BankError: Error {
    case insufficientFunds
}

struct TimeoutError: Error {}

func userURL(id: String) -> URL { URL(string: "https://api.example.com/users/\(id)")! }
func postURL(id: String) -> URL { URL(string: "https://api.example.com/posts/\(id)")! }
func commentsURL(postId: String) -> URL { URL(string: "https://api.example.com/comments/\(postId)")! }


// MARK: - The Problem: Callback Hell

/// Traditional callback-based async code.
///
/// Problems with callbacks:
/// - Deeply nested code ("callback hell")
/// - Hard to handle errors consistently
/// - Easy to forget to call completion
/// - Easy to forget .resume() on data tasks
/// - No structured flow - hard to follow logic
///
/// This approach is shown for contrast with async/await.
func fetchUserCallback(id: String, completion: @escaping (Result<User, Error>) -> Void) {
    URLSession.shared.dataTask(with: userURL(id: id)) { data, response, error in
        if let error = error {
            completion(.failure(error))
            return  // Easy to forget!
        }
        
        guard let data = data else {
            completion(.failure(NetworkError.noData))
            return
        }
        
        do {
            let user = try JSONDecoder().decode(User.self, from: data)
            completion(.success(user))
        } catch {
            completion(.failure(error))
        }
    }.resume()  // Easy to forget!
}


// MARK: - The Solution: async/await

/// Fetches a user using modern async/await syntax.
///
/// Benefits over callbacks:
/// - Linear, readable code
/// - Automatic error propagation with `throws`
/// - No callback nesting
/// - Clear suspension points
///
/// ## How It Works
/// - `async` marks the function as asynchronous (can suspend)
/// - `await` marks suspension points (thread can do other work)
/// - `throws` propagates errors like synchronous code
///
/// - Parameter id: The user ID to fetch.
/// - Returns: The fetched User.
/// - Throws: Network or decoding errors.
func fetchUser(id: String) async throws -> User {
    let (data, _) = try await URLSession.shared.data(from: userURL(id: id))
    return try JSONDecoder().decode(User.self, from: data)
}

/// Fetches user posts asynchronously.
func fetchUserPosts(userId: String) async throws -> [Post] {
    let (data, _) = try await URLSession.shared.data(from: postURL(id: userId))
    return try JSONDecoder().decode([Post].self, from: data)
}

/// Fetches post comments asynchronously.
func fetchPostComments(postId: String) async throws -> [Comment] {
    let (data, _) = try await URLSession.shared.data(from: commentsURL(postId: postId))
    return try JSONDecoder().decode([Comment].self, from: data)
}

/// Loads all user data with clean, linear async code.
///
/// Compare this to the nested callback version - much cleaner!
/// Each `await` is a suspension point where the thread can do other work.
func loadUserData(userId: String) async throws {
    let user = try await fetchUser(id: userId)
    let posts = try await fetchUserPosts(userId: user.id)
    
    guard let firstPost = posts.first else { return }
    let comments = try await fetchPostComments(postId: firstPost.id)
    
    print("User: \(user), Posts: \(posts.count), Comments: \(comments.count)")
}


// MARK: - Task: Entry Point to Async Code

/// Calling async functions from synchronous context.
///
/// `Task` creates an async context from synchronous code.
/// The task runs concurrently and independently.
func demonstrateTask() {
    // Basic Task
    Task {
        do {
            try await loadUserData(userId: "123")
        } catch {
            print("Error: \(error)")
        }
    }
    
    // Task with return value
    let task = Task { () -> String in
        try await Task.sleep(nanoseconds: 1_000_000_000)
        return "Completed"
    }
    
    // Task priority
    Task(priority: .high) {
        // High priority work
    }
    
    Task(priority: .background) {
        // Low priority background work
    }
}

/// Demonstrates task cancellation.
///
/// Tasks should check for cancellation and exit early when cancelled.
/// This is cooperative - the task must check `Task.isCancelled`.
func demonstrateCancellation() {
    let longRunningTask = Task {
        for i in 1...10 {
            // Check for cancellation
            guard !Task.isCancelled else {
                print("Cancelled at \(i)")
                return
            }
            
            try await Task.sleep(nanoseconds: 100_000_000)
            print("Step \(i)")
        }
    }
    
    // Cancel after 200ms
    Task {
        try await Task.sleep(nanoseconds: 200_000_000)
        longRunningTask.cancel()
    }
}


// MARK: - Structured Concurrency with async let

/// Fetches multiple resources in parallel using async let.
///
/// `async let` starts execution immediately and runs concurrently.
/// Values are awaited when actually needed.
///
/// ## Sequential vs Parallel
/// ```swift
/// // Sequential (slow):
/// let a = try await fetchA()
/// let b = try await fetchB()
///
/// // Parallel (fast):
/// async let a = fetchA()
/// async let b = fetchB()
/// let results = try await (a, b)
/// ```
///
/// - Returns: Tuple of user, posts, and settings.
func fetchParallel() async throws -> (User, [Post]) {
    // All start immediately, run in parallel
    async let user = fetchUser(id: "123")
    async let posts = fetchUserPosts(userId: "123")
    
    // Wait for all results
    return try await (user, posts)
    // Total time = max(user, posts), not sum
}


// MARK: - TaskGroup for Dynamic Concurrency

/// Fetches multiple users in parallel using TaskGroup.
///
/// Use `TaskGroup` when:
/// - Number of tasks is dynamic (not known at compile time)
/// - You need to collect results from many parallel operations
/// - You want to limit concurrency
///
/// ## Example
/// ```swift
/// let users = try await fetchAllUsers(ids: ["1", "2", "3"])
/// ```
///
/// - Parameter ids: Array of user IDs to fetch.
/// - Returns: Array of fetched users.
func fetchAllUsers(ids: [String]) async throws -> [User] {
    try await withThrowingTaskGroup(of: User.self) { group in
        // Add tasks dynamically
        for id in ids {
            group.addTask {
                try await fetchUser(id: id)
            }
        }
        
        // Collect results
        var users: [User] = []
        for try await user in group {
            users.append(user)
        }
        
        return users
    }
}


// MARK: - Actors: Thread-Safe Shared State

/// An UNSAFE counter demonstrating data race problems.
///
/// ⚠️ Multiple tasks modifying `count` simultaneously can corrupt data.
/// This is shown for educational purposes - don't use this pattern!
class UnsafeCounter {
    var count = 0
    
    func increment() {
        count += 1  // Not thread-safe!
    }
}

/// A thread-safe counter using Actor.
///
/// Actors automatically serialize access to their mutable state.
/// All actor methods and properties require `await` from outside.
///
/// ## How Actors Work
/// - Only one task can execute actor code at a time
/// - Access from outside requires `await`
/// - Internal access is synchronous
/// - Prevents data races at compile time
///
/// ## Usage
/// ```swift
/// let counter = SafeCounter()
/// await counter.increment()
/// let value = await counter.getCount()
/// ```
actor SafeCounter {
    var count = 0
    
    /// Increments the count (safe - actor serializes access).
    func increment() {
        count += 1
    }
    
    /// Returns the current count.
    func getCount() -> Int {
        return count
    }
}

/// A practical image cache using Actor.
///
/// Demonstrates:
/// - Thread-safe caching
/// - Deduplicating in-flight requests
/// - Proper error handling with cleanup
actor ImageCache {
    private var cache: [URL: Data] = [:]
    private var inProgress: [URL: Task<Data, Error>] = [:]
    
    /// Fetches an image, using cache or in-progress request if available.
    func image(for url: URL) async throws -> Data {
        // Return cached if available
        if let cached = cache[url] {
            return cached
        }
        
        // If already fetching, wait for that task
        if let existing = inProgress[url] {
            return try await existing.value
        }
        
        // Start new fetch
        let task = Task {
            let (data, _) = try await URLSession.shared.data(from: url)
            return data
        }
        
        inProgress[url] = task
        
        do {
            let data = try await task.value
            cache[url] = data
            inProgress[url] = nil
            return data
        } catch {
            inProgress[url] = nil
            throw error
        }
    }
}


// MARK: - nonisolated: Opting Out of Actor Isolation

/// A bank account demonstrating nonisolated members.
///
/// `nonisolated` members can be accessed without `await`
/// but can only access immutable data.
actor BankAccount {
    let accountNumber: String  // Immutable - no synchronization needed
    var balance: Double
    
    init(accountNumber: String, initialBalance: Double) {
        self.accountNumber = accountNumber
        self.balance = initialBalance
    }
    
    /// Deposits money (requires await from outside).
    func deposit(amount: Double) {
        balance += amount
    }
    
    /// Withdraws money with validation.
    func withdraw(amount: Double) throws {
        guard amount <= balance else {
            throw BankError.insufficientFunds
        }
        balance -= amount
    }
    
    /// Nonisolated - can be called without await.
    ///
    /// Only safe because it accesses immutable `accountNumber`.
    nonisolated var displayNumber: String {
        "****\(accountNumber.suffix(4))"
    }
    
    /// Nonisolated method accessing only immutable data.
    nonisolated func describe() -> String {
        "Account: \(displayNumber)"
    }
}


// MARK: - @MainActor: UI Thread Safety

/// A view model that ensures UI updates happen on the main thread.
///
/// `@MainActor` guarantees all property access and method calls
/// happen on the main thread - critical for UI updates.
///
/// ## Why Main Thread Matters
/// - UIKit/AppKit require main thread for UI updates
/// - SwiftUI observes changes on main thread
/// - Crashes or undefined behavior if violated
@MainActor
class MainActorViewModel {
    var items: [Item] = []
    var isLoading: Bool = false
    var errorMessage: String?
    
    /// Loads items asynchronously, updating UI on main thread.
    func loadItems() async {
        isLoading = true  // Safe - we're @MainActor
        
        defer { isLoading = false }
        
        do {
            // This runs off main thread
            let fetched = try await fetchItemsFromNetwork()
            
            // This assignment is on main thread (we're @MainActor)
            items = fetched
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func fetchItemsFromNetwork() async throws -> [Item] {
        // Network fetch...
        return []
    }
}

/// Demonstrates MainActor.run for switching to main thread.
func demonstrateMainActorRun() async {
    // Do heavy work off main thread
    let result = await heavyComputation()
    
    // Switch to main thread for UI update
    await MainActor.run {
        // Update UI here
        print("Updating UI with: \(result)")
    }
}

func heavyComputation() async -> String {
    // Simulate heavy work
    return "Result"
}


// MARK: - Sendable: Safe Data Transfer

/// A Sendable configuration struct.
///
/// Value types with all Sendable properties are implicitly Sendable.
/// Classes must be `final` with immutable properties.
struct SafeConfig: Sendable {
    let apiKey: String
    let timeout: TimeInterval
}

/// A manually thread-safe cache using @unchecked Sendable.
///
/// Use `@unchecked Sendable` when you've manually ensured thread safety
/// but the compiler can't verify it.
///
/// ⚠️ Only use when you're certain the implementation is thread-safe!
final class LockProtectedCache: @unchecked Sendable {
    private var cache: [String: Data] = [:]
    private var lock = NSLock()
    
    subscript(key: String) -> Data? {
        get {
            lock.lock()
            defer { lock.unlock() }
            return cache[key]
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            cache[key] = newValue
        }
    }
}


// MARK: - AsyncSequence and AsyncStream

/// A countdown that yields numbers asynchronously.
///
/// `AsyncSequence` is like `Sequence` but for async iteration.
/// Each element is awaited as it becomes available.
struct Countdown: AsyncSequence {
    typealias Element = Int
    
    let start: Int
    let delay: TimeInterval
    
    struct AsyncIterator: AsyncIteratorProtocol {
        var current: Int
        let delay: TimeInterval
        
        mutating func next() async throws -> Int? {
            guard current > 0 else { return nil }
            
            try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            let value = current
            current -= 1
            return value
        }
    }
    
    func makeAsyncIterator() -> AsyncIterator {
        AsyncIterator(current: start, delay: delay)
    }
}

/// Creates a number stream using AsyncStream.
///
/// `AsyncStream` is an easier way to create async sequences,
/// especially for bridging callback-based APIs.
func numberStream() -> AsyncStream<Int> {
    AsyncStream { continuation in
        Task {
            for i in 1...10 {
                continuation.yield(i)
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
            continuation.finish()
        }
    }
}


// MARK: - Continuations: Bridging Callback APIs

/// Converts a callback-based function to async/await.
///
/// Use `withCheckedContinuation` for non-throwing callbacks
/// and `withCheckedThrowingContinuation` for throwing ones.
///
/// ⚠️ CRITICAL: Must call resume exactly ONCE!
/// - Not calling = task hangs forever
/// - Calling twice = crash
func fetchDataAsync(url: URL) async throws -> Data {
    try await withCheckedThrowingContinuation { continuation in
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                continuation.resume(throwing: error)
            } else if let data = data {
                continuation.resume(returning: data)
            } else {
                continuation.resume(throwing: NetworkError.noData)
            }
        }.resume()
    }
}


// MARK: - Practical Patterns

/// A view model with proper loading state management.
///
/// Demonstrates:
/// - Cancelling previous requests
/// - Checking cancellation before updating state
/// - Using defer for cleanup
@MainActor
class ContentViewModel: ObservableObject {
    enum LoadingState<T> {
        case idle
        case loading
        case loaded(T)
        case error(Error)
    }
    
    var state: LoadingState<[Item]> = .idle
    private var loadTask: Task<Void, Never>?
    
    /// Loads items, cancelling any previous load.
    func load() {
        loadTask?.cancel()
        
        loadTask = Task {
            state = .loading
            
            do {
                let items = try await fetchItems()
                
                // Check cancellation before updating state
                guard !Task.isCancelled else { return }
                
                state = .loaded(items)
            } catch {
                guard !Task.isCancelled else { return }
                state = .error(error)
            }
        }
    }
    
    /// Cancels the current load operation.
    func cancel() {
        loadTask?.cancel()
        loadTask = nil
    }
    
    private func fetchItems() async throws -> [Item] {
        return []
    }
}

/// Retries an operation with exponential backoff.
///
/// Useful for unreliable network operations.
///
/// - Parameters:
///   - maxAttempts: Maximum retry attempts.
///   - initialDelay: Starting delay between retries.
///   - operation: The async operation to retry.
/// - Returns: The successful result.
/// - Throws: The last error after all retries exhausted.
func fetchWithRetry<T>(
    maxAttempts: Int = 3,
    initialDelay: TimeInterval = 1,
    operation: () async throws -> T
) async throws -> T {
    var lastError: Error?
    var delay = initialDelay
    
    for attempt in 1...maxAttempts {
        do {
            return try await operation()
        } catch {
            lastError = error
            
            if attempt < maxAttempts {
                try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                delay *= 2  // Exponential backoff
            }
        }
    }
    
    throw lastError!
}

/// Executes an operation with a timeout.
///
/// Uses a task group to race the operation against a timeout.
///
/// - Parameters:
///   - seconds: Timeout duration.
///   - operation: The async operation.
/// - Returns: The operation result.
/// - Throws: `TimeoutError` if timeout exceeded.
func withTimeout<T>(
    seconds: TimeInterval,
    operation: @escaping () async throws -> T
) async throws -> T {
    try await withThrowingTaskGroup(of: T.self) { group in
        group.addTask {
            try await operation()
        }
        
        group.addTask {
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            throw TimeoutError()
        }
        
        let result = try await group.next()!
        group.cancelAll()
        return result
    }
}
