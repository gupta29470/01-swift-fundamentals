//
//  pratical_exercise.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 16/01/26.
//

// =============================================================================
// MARK: - PRACTICAL EXERCISE: ASYNC NOTE-TAKING SYSTEM
// =============================================================================
//
// This exercise combines all Swift fundamentals into a real-world example:
// - Models with Codable and Equatable
// - Custom Error types with LocalizedError
// - Property Wrappers for validation
// - Actors for thread-safe caching and storage
// - Protocols for abstraction
// - Async/await for networking
// - @MainActor for UI state management
// - Extensions for utility methods
// - Custom operators for pattern matching
//
// =============================================================================

import Foundation


// MARK: - Errors

/// All possible errors from the note service.
///
/// Conforms to `LocalizedError` for user-facing messages.
/// Uses associated values to provide context about the error.
enum NoteServiceError: LocalizedError {
    case notFound(id: UUID)
    case savedFailed(underlying: Error)
    case loadFailed(underlying: Error)
    case invalidData
    case networkError(underlying: Error)
    case timeout
    
    /// User-facing error description.
    var errorDescription: String? {
        switch self {
        case .notFound(let id):
            return "Note not found: \(id)"
        case .savedFailed(let error):
            return "Failed to save: \(error.localizedDescription)"
        case .loadFailed(let error):
            return "Failed to load: \(error.localizedDescription)"
        case .invalidData:
            return "Invalid data format"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .timeout:
            return "Operation timed out"
        }
    }
}


// MARK: - Models

/// A note with full metadata and sync status.
///
/// Conforms to:
/// - `Identifiable`: For SwiftUI list identification
/// - `Codable`: For JSON encoding/decoding
/// - `Sendable`: For safe passing across concurrency boundaries
/// - `Equatable`: For comparison (by ID)
struct Note: Identifiable, Codable, Sendable, Equatable {
    let id: UUID
    var title: String
    var content: String
    var tags: Set<String>
    var createdAt: Date
    var updatedAt: Date
    var isFavorite: Bool
    var syncStatus: SyncStatus
    
    /// Represents the synchronization state with the server.
    enum SyncStatus: String, Codable, Sendable {
        case synced
        case pending
        case failed
    }
    
    /// Creates a new note with default values.
    init(
        id: UUID = UUID(),
        title: String,
        content: String = "",
        tags: Set<String> = [],
        isFavorite: Bool = false
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.tags = tags
        self.isFavorite = isFavorite
        self.createdAt = Date()
        self.updatedAt = Date()
        self.syncStatus = .pending
    }
    
    /// Updates note properties and marks as pending sync.
    ///
    /// Only non-nil parameters are updated.
    mutating func update(
        title: String? = nil,
        content: String? = nil,
        tags: Set<String>? = nil
    ) {
        if let title = title { self.title = title }
        if let content = content { self.content = content }
        if let tags = tags { self.tags = tags }
        self.updatedAt = Date()
        self.syncStatus = .pending
    }
}


// MARK: - Property Wrappers

/// Property wrapper that automatically trims whitespace.
@propertyWrapper
struct Trimmed: Sendable {
    private var value: String = ""
    
    var wrappedValue: String {
        get { value }
        set { value = newValue.trimmingCharacters(in: .whitespacesAndNewlines) }
    }
    
    init(wrappedValue: String) {
        self.wrappedValue = wrappedValue
    }
}


/// Property wrapper that clamps values to a range.
@propertyWrapper
struct Clamped<Value: Comparable>: Sendable {
    private var value: Value
    private let range: ClosedRange<Value>
    
    var wrappedValue: Value {
        get { value }
        set { value = min(max(newValue, range.lowerBound), range.upperBound) }
    }
    
    init(wrappedValue: Value, _ range: ClosedRange<Value>) {
        self.range = range
        self.value = min(max(wrappedValue, range.lowerBound), range.upperBound)
    }
}


// MARK: - Note Cache Actor

/// Thread-safe LRU cache for notes.
///
/// Uses an actor to ensure thread-safe access.
/// Implements basic LRU eviction based on last access time.
actor NoteCache {
    private var cache: [UUID: Note] = [:]
    private var lastAccess: [UUID: Date] = [:]
    private let maxSize: Int
    
    init(maxSize: Int = 100) {
        self.maxSize = maxSize
    }
    
    /// Retrieves a note from cache, updating access time.
    func get(_ id: UUID) -> Note? {
        if let note = cache[id] {
            lastAccess[id] = Date()
            return note
        }
        return nil
    }
    
    /// Stores a note in cache, evicting old entries if needed.
    func set(_ note: Note) {
        cache[note.id] = note
        lastAccess[note.id] = Date()
        
        if cache.count > maxSize {
            evictOldest()
        }
    }
    
    /// Removes a note from cache.
    func remove(_ id: UUID) {
        cache.removeValue(forKey: id)
        lastAccess.removeValue(forKey: id)
    }
    
    /// Clears all cached notes.
    func clear() {
        cache.removeAll()
        lastAccess.removeAll()
    }
    
    /// Evicts the least recently used entries.
    private func evictOldest() {
        let sortedByAccess = lastAccess.sorted { $0.value < $1.value }
        let toRemove = sortedByAccess.prefix(cache.count - maxSize)
        
        for (id, _) in toRemove {
            cache.removeValue(forKey: id)
            lastAccess.removeValue(forKey: id)
        }
    }
    
    /// All cached notes.
    var allCached: [Note] {
        Array(cache.values)
    }
    
    /// Number of cached notes.
    var count: Int {
        cache.count
    }
}


// MARK: - Note Storage Protocol

/// Protocol for note persistence backends.
///
/// Allows swapping storage implementations (memory, file, Core Data).
protocol NoteStorage: Sendable {
    func save(_ notes: [Note]) async throws
    func load() async throws -> [Note]
    func save(_ note: Note) async throws
    func delete(_ id: UUID) async throws
}


// MARK: - In-Memory Storage

/// Simple in-memory storage implementation.
///
/// Uses actor for thread safety.
/// Data is lost when app terminates.
actor InMemoryStorage: NoteStorage {
    private var notes: [UUID: Note] = [:]
    
    func save(_ notes: [Note]) async throws {
        for note in notes {
            self.notes[note.id] = note
        }
    }
    
    func load() async throws -> [Note] {
        Array(notes.values)
    }
    
    func save(_ note: Note) async throws {
        notes[note.id] = note
    }
    
    func delete(_ id: UUID) async throws {
        notes.removeValue(forKey: id)
    }
}


// MARK: - Mock Network Service

/// Simulates network operations for testing.
///
/// Can simulate failures and configurable latency.
actor MockNetworkService {
    private var serverNotes: [UUID: Note] = [:]
    private var shouldFail = false
    private var latency: TimeInterval = 0.5
    
    /// Enables/disables simulated network failures.
    func simulateFailure(_ fail: Bool) {
        shouldFail = fail
    }
    
    /// Sets simulated network latency.
    func setLatency(_ seconds: TimeInterval) {
        latency = seconds
    }
    
    /// Fetches all notes from the "server".
    func fetchNotes() async throws -> [Note] {
        try await Task.sleep(nanoseconds: UInt64(latency * 1_000_000_000))
        
        if shouldFail {
            throw NoteServiceError.networkError(underlying: URLError(.notConnectedToInternet))
        }
        
        return Array(serverNotes.values)
    }
    
    /// Syncs a note to the "server".
    func syncNote(_ note: Note) async throws -> Note {
        try await Task.sleep(nanoseconds: UInt64(latency * 1_000_000_000))
        
        if shouldFail {
            throw NoteServiceError.networkError(underlying: URLError(.notConnectedToInternet))
        }
        
        var synced = note
        synced.syncStatus = .synced
        serverNotes[note.id] = synced
        return synced
    }
    
    /// Deletes a note from the "server".
    func deleteNote(_ id: UUID) async throws {
        try await Task.sleep(nanoseconds: UInt64(latency * 1_000_000_000))
        
        if shouldFail {
            throw NoteServiceError.networkError(underlying: URLError(.notConnectedToInternet))
        }
        
        serverNotes.removeValue(forKey: id)
    }
}


// MARK: - Note Service

/// The main note service coordinating cache, storage, and network.
///
/// Provides CRUD operations with automatic caching and background sync.
actor NoteService {
    private var notes: [UUID: Note] = [:]
    private let cache: NoteCache
    private let storage: NoteStorage
    private let network: MockNetworkService
    
    init(
        storage: NoteStorage = InMemoryStorage(),
        network: MockNetworkService = MockNetworkService(),
        cacheSize: Int = 50
    ) {
        self.storage = storage
        self.network = network
        self.cache = NoteCache(maxSize: cacheSize)
    }
    
    // MARK: - CRUD Operations
    
    /// Creates a new note.
    ///
    /// - Parameters:
    ///   - title: Note title (cannot be empty).
    ///   - content: Note content.
    ///   - tags: Set of tags.
    /// - Returns: The created note.
    /// - Throws: `invalidData` if title is empty.
    func create(
        title: String,
        content: String = "",
        tags: Set<String> = []
    ) async throws -> Note {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw NoteServiceError.invalidData
        }
        
        let note = Note(title: title, content: content, tags: tags)
        notes[note.id] = note
        
        await cache.set(note)
        try await storage.save(note)
        
        // Sync in background
        Task {
            await syncNote(note.id)
        }
        
        return note
    }
    
    /// Retrieves a note by ID.
    ///
    /// Checks cache first, then local storage.
    func get(_ id: UUID) async throws -> Note {
        // Check cache first
        if let cached = await cache.get(id) {
            return cached
        }
        
        // Check local storage
        if let note = notes[id] {
            await cache.set(note)
            return note
        }
        
        throw NoteServiceError.notFound(id: id)
    }
    
    /// Updates an existing note.
    func update(
        _ id: UUID,
        title: String? = nil,
        content: String? = nil,
        tags: Set<String>? = nil
    ) async throws -> Note {
        guard var note = notes[id] else {
            throw NoteServiceError.notFound(id: id)
        }
        
        note.update(title: title, content: content, tags: tags)
        notes[id] = note
        
        await cache.set(note)
        try await storage.save(note)
        
        // Sync in background
        Task {
            await syncNote(note.id)
        }
        
        return note
    }
    
    /// Deletes a note.
    func delete(_ id: UUID) async throws {
        guard notes[id] != nil else {
            throw NoteServiceError.notFound(id: id)
        }
        
        notes.removeValue(forKey: id)
        await cache.remove(id)
        try await storage.delete(id)
        
        // Sync deletion in background
        Task {
            do {
                try await network.deleteNote(id)
            } catch {
                print("Failed to sync deletion: \(error)")
            }
        }
    }
    
    /// Toggles the favorite status of a note.
    func toggleFavorite(_ id: UUID) async throws -> Note {
        guard var note = notes[id] else {
            throw NoteServiceError.notFound(id: id)
        }
        
        note.isFavorite.toggle()
        note.updatedAt = Date()
        note.syncStatus = .pending
        notes[id] = note
        
        await cache.set(note)
        try await storage.save(note)
        
        return note
    }
    
    // MARK: - Query Operations
    
    /// All notes sorted by update date (newest first).
    var allNotes: [Note] {
        Array(notes.values).sorted { $0.updatedAt > $1.updatedAt }
    }
    
    /// All favorite notes.
    var favoriteNotes: [Note] {
        notes.values.filter { $0.isFavorite }.sorted { $0.updatedAt > $1.updatedAt }
    }
    
    /// Notes pending synchronization.
    var pendingSync: [Note] {
        notes.values.filter { $0.syncStatus == .pending }
    }
    
    /// Searches notes by query string.
    func search(query: String) -> [Note] {
        guard !query.isEmpty else { return allNotes }
        
        let lowercased = query.lowercased()
        return notes.values.filter { note in
            note.title.lowercased().contains(lowercased) ||
            note.content.lowercased().contains(lowercased) ||
            note.tags.contains { $0.lowercased().contains(lowercased) }
        }.sorted { $0.updatedAt > $1.updatedAt }
    }
    
    /// Filters notes by tag.
    func filter(by tag: String) -> [Note] {
        notes.values.filter { $0.tags.contains(tag) }.sorted { $0.updatedAt > $1.updatedAt }
    }
    
    // MARK: - Sync Operations
    
    /// Syncs a single note to the server.
    private func syncNote(_ id: UUID) async {
        guard var note = notes[id] else { return }
        
        do {
            let synced = try await network.syncNote(note)
            notes[id] = synced
            await cache.set(synced)
            try await storage.save(synced)
        } catch {
            note.syncStatus = .failed
            notes[id] = note
            print("Sync failed for note \(id): \(error)")
        }
    }
    
    /// Syncs all pending notes in parallel.
    func syncAll() async {
        let pending = pendingSync
        
        await withTaskGroup(of: Void.self) { group in
            for note in pending {
                group.addTask {
                    await self.syncNote(note.id)
                }
            }
        }
    }
    
    /// Refreshes notes from the server.
    func refreshFromServer() async throws {
        let serverNotes = try await network.fetchNotes()
        
        for note in serverNotes {
            notes[note.id] = note
            await cache.set(note)
        }
        
        try await storage.save(Array(notes.values))
    }
    
    // MARK: - Bulk Operations
    
    /// Adds a tag to multiple notes.
    func addTag(_ tag: String, to ids: [UUID]) async throws {
        for id in ids {
            guard var note = notes[id] else { continue }
            note.tags.insert(tag)
            note.updatedAt = Date()
            note.syncStatus = .pending
            notes[id] = note
            await cache.set(note)
        }
        
        try await storage.save(Array(notes.values))
    }
    
    /// Deletes all notes.
    func deleteAll() async throws {
        notes.removeAll()
        await cache.clear()
        try await storage.save([])
    }
}


// MARK: - View Model

/// Main view model for the notes UI.
///
/// Marked `@MainActor` to ensure all UI updates happen on main thread.
/// Uses `@Published` properties for SwiftUI observation.
@MainActor
class NotesViewModel: ObservableObject {
    @Published private(set) var notes: [Note] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var error: Error?
    @Published var searchQuery: String = ""
    @Published var selectedTag: String?
    
    @Clamped(1...100) private(set) var pageSize: Int = 20
    
    private let service: NoteService
    private var loadTask: Task<Void, Never>?
    private var searchTask: Task<Void, Never>?
    
    init(service: NoteService = NoteService()) {
        self.service = service
    }
    
    /// Notes filtered by current search query and selected tag.
    var filteredNotes: [Note] {
        var result = notes
        
        if let tag = selectedTag {
            result = result.filter { $0.tags.contains(tag) }
        }
        
        if !searchQuery.isEmpty {
            let query = searchQuery.lowercased()
            result = result.filter { note in
                note.title.lowercased().contains(query) ||
                note.content.lowercased().contains(query)
            }
        }
        
        return result
    }
    
    /// All unique tags across all notes.
    var allTags: [String] {
        Array(Set(notes.flatMap { $0.tags })).sorted()
    }
    
    // MARK: - Actions
    
    /// Loads all notes from the service.
    func loadNotes() {
        loadTask?.cancel()
        
        loadTask = Task {
            isLoading = true
            error = nil
            
            notes = await service.allNotes
            
            isLoading = false
        }
    }
    
    /// Creates a new note.
    func createNote(title: String, content: String = "", tags: Set<String> = []) async {
        isLoading = true
        error = nil
        
        do {
            let note = try await service.create(title: title, content: content, tags: tags)
            notes.insert(note, at: 0)
        } catch {
            self.error = error
        }
        
        isLoading = false
    }
    
    /// Updates an existing note.
    func updateNote(
        _ id: UUID,
        title: String? = nil,
        content: String? = nil,
        tags: Set<String>? = nil
    ) async {
        isLoading = true
        
        do {
            let updated = try await service.update(id, title: title, content: content, tags: tags)
            if let index = notes.firstIndex(where: { $0.id == id }) {
                notes[index] = updated
            }
        } catch {
            self.error = error
        }
        
        isLoading = false
    }
    
    /// Deletes a note.
    func deleteNote(_ id: UUID) async {
        do {
            try await service.delete(id)
            notes.removeAll { $0.id == id }
        } catch {
            self.error = error
        }
    }
    
    /// Toggles favorite status.
    func toggleFavorite(_ id: UUID) async {
        do {
            let updated = try await service.toggleFavorite(id)
            if let index = notes.firstIndex(where: { $0.id == id }) {
                notes[index] = updated
            }
        } catch {
            self.error = error
        }
    }
    
    /// Debounced search.
    func search(_ query: String) async {
        searchTask?.cancel()
        
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }
            
            searchQuery = query
        }
    }
    
    /// Refreshes from server.
    func refresh() async {
        isLoading = true
        error = nil
        
        do {
            try await service.refreshFromServer()
            notes = await service.allNotes
        } catch {
            self.error = error
        }
        
        isLoading = false
    }
    
    /// Syncs all pending notes.
    func syncPending() async {
        await service.syncAll()
        notes = await service.allNotes
    }
}


// MARK: - Note Extensions

extension Note {
    /// Truncated content for preview.
    var shortContent: String {
        if content.count <= 100 {
            return content
        }
        return String(content.prefix(100)) + "..."
    }
    
    /// Formatted date string.
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: updatedAt)
    }
    
    /// Icon representing sync status.
    var syncStatusIcon: String {
        switch syncStatus {
        case .synced: return "✓"
        case .pending: return "↻"
        case .failed: return "✗"
        }
    }
}


extension Array where Element == Note {
    /// Groups notes by a string property.
    func grouped(by keyPath: KeyPath<Note, String>) -> [String: [Note]] {
        Dictionary(grouping: self) { $0[keyPath: keyPath] }
    }
    
    /// Separates notes into favorites and others.
    var byFavorite: (favorites: [Note], others: [Note]) {
        let favorites = filter { $0.isFavorite }
        let others = filter { !$0.isFavorite }
        return (favorites, others)
    }
}


// MARK: - Custom Operator

/// Pattern matching operator for searching notes.
infix operator ~= : ComparisonPrecedence

/// Matches a pattern against a note's title, content, and tags.
func ~= (pattern: String, note: Note) -> Bool {
    let lowercased = pattern.lowercased()
    return note.title.lowercased().contains(lowercased) ||
           note.content.lowercased().contains(lowercased) ||
           note.tags.contains { $0.lowercased().contains(lowercased) }
}


// MARK: - Demo

/// Demonstrates the complete note system.
func runDemo() async {
    print("=== Note Service Demo ===\n")
    
    let service = NoteService()
    let viewModel = await NotesViewModel(service: service)
    
    // Create notes
    print("Creating notes...")
    await viewModel.createNote(
        title: "iOS Learning Day 1",
        content: "Started Swift fundamentals. Covered optionals, closures, and async/await.",
        tags: ["ios", "swift", "learning"]
    )
    
    await viewModel.createNote(
        title: "Project Ideas",
        content: "AI Notes app with semantic search and streaming responses.",
        tags: ["ios", "ai", "project"]
    )
    
    await viewModel.createNote(
        title: "Career Roadmap",
        content: "12-week iOS transition plan. Target: ₹80-120 LPA remote positions.",
        tags: ["career", "planning"]
    )
    
    print("Created \(await viewModel.notes.count) notes\n")
    
    // Display notes
    print("All Notes:")
    for note in await viewModel.notes {
        print("  \(note.syncStatusIcon) \(note.title)")
        print("    Tags: \(note.tags.joined(separator: ", "))")
        print("    Updated: \(note.formattedDate)")
        print()
    }
    
    // Search
    await viewModel.search("ios")
    try? await Task.sleep(nanoseconds: 500_000_000)
    print("Search results for 'ios':")
    for note in await viewModel.filteredNotes {
        print("  - \(note.title)")
    }
    print()
    
    // Toggle favorite
    if let firstNote = await viewModel.notes.first {
        await viewModel.toggleFavorite(firstNote.id)
        print("Toggled favorite for: \(firstNote.title)")
        print("Favorites count: \(await viewModel.notes.filter { $0.isFavorite }.count)\n")
    }
    
    // Pattern matching with custom operator
    let testNote = await viewModel.notes.first!
    if "swift" ~= testNote {
        print("Note '\(testNote.title)' matches 'swift'")
    }
    
    // Sync
    print("\nSyncing pending notes...")
    await viewModel.syncPending()
    
    print("\nFinal state:")
    for note in await viewModel.notes {
        print("  \(note.syncStatusIcon) \(note.title) - \(note.syncStatus.rawValue)")
    }
    
    print("\n=== Demo Complete ===")
}

// Run the demo
Task {
    await runDemo()
}
