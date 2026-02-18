//
//  note_app_model.swift
//  
//
//  Created by Aakash Madhavlal Gupta on 05/12/25.
//

import Foundation

// =============================================================================
// MARK: - PRACTICAL EXAMPLE: SYNCHRONOUS NOTE APP MODEL
// =============================================================================
//
// This file demonstrates Swift fundamentals (sections 1-12) combined into
// a practical note-taking system WITHOUT async/await.
//
// Concepts Used:
// - Structs and Classes
// - Enums with associated values
// - Protocols for abstraction
// - Error handling with custom errors
// - Computed properties
// - Extensions
// - Closures (in higher-order functions)
// - Generics (in Swift standard library usage)
//
// =============================================================================


// MARK: - Error Types

/// Errors that can occur during note operations.
///
/// Conforms to `LocalizedError` for user-facing messages.
/// Uses associated values to provide context about the error.
enum NoteError: LocalizedError {
    case emptyTitle
    case notFound(id: UUID)
    case invalidOperation(String)
    
    /// User-facing error description.
    var errorDescription: String? {
        switch self {
        case .emptyTitle:
            return "Note title cannot be empty"
        case .notFound(let id):
            return "Note with id \(id) not found"
        case .invalidOperation(let message):
            return "Invalid operation: \(message)"
        }
    }
}


// MARK: - Models

/// A note with title, content, tags, and metadata.
///
/// Conforms to:
/// - `Identifiable`: Unique ID for SwiftUI lists
/// - `Equatable`: Custom equality based on ID only
///
/// ## Design Decisions
/// - `id` is immutable (let) - notes keep their identity
/// - `tags` is a Set for uniqueness and fast lookup
/// - Timestamps are auto-generated
struct Note: Identifiable, Equatable {
    let id: UUID
    var title: String
    var content: String
    var tags: Set<String>
    var createdAt: Date
    var updatedAt: Date
    var isFavourite: Bool
    
    /// Creates a new note with auto-generated ID and timestamps.
    init(
        id: UUID = UUID(),
        title: String,
        content: String,
        tags: Set<String>,
        isFavourite: Bool = false
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.tags = tags
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isFavourite = isFavourite
    }
    
    /// Two notes are equal if they have the same ID.
    static func == (lhs: Note, rhs: Note) -> Bool {
        return lhs.id == rhs.id
    }
}


// MARK: - Sort Options

/// Available sorting options for notes.
///
/// Uses enum with associated values for direction (ascending/descending).
/// The `comparator()` method returns a closure for use with `sorted(by:)`.
enum NoteSortOption {
    case title(ascending: Bool)
    case createdAt(ascending: Bool)
    case updatedAt(ascending: Bool)
    
    /// Returns a comparison closure for sorting notes.
    ///
    /// - Returns: A closure that compares two notes.
    func comparator() -> (Note, Note) -> Bool {
        switch self {
        case .title(let ascending):
            return ascending ?
                { $0.title.lowercased() < $1.title.lowercased() } :
                { $0.title.lowercased() > $1.title.lowercased() }
        case .createdAt(let ascending):
            return ascending ?
                { $0.createdAt < $1.createdAt } :
                { $0.createdAt > $1.createdAt }
        case .updatedAt(let ascending):
            return ascending ?
                { $0.updatedAt < $1.updatedAt } :
                { $0.updatedAt > $1.updatedAt }
        }
    }
}


// MARK: - Search Result

/// Wraps a note with information about how it matched a search.
///
/// Allows UI to highlight matching fields or show match type.
struct SearchResult {
    let note: Note
    let matchType: MatchType
    
    /// Where the search query matched.
    enum MatchType {
        case content
        case title
        case tag
        case multiple  // Matched in more than one place
    }
}


// MARK: - Statistics

/// Aggregate statistics about the note collection.
///
/// Computed by `NoteManager.statistics()` for dashboard display.
struct NoteStatistics {
    let totalNotes: Int
    let favoriteNotes: Int
    let uniqueTags: Int
    let averageContentLength: Int
    let mostUsedTags: [(tag: String, count: Int)]
}


// MARK: - Protocol for Storage

/// Abstraction for note persistence.
///
/// Allows swapping storage backends (memory, file, Core Data)
/// without changing the NoteManager.
protocol NoteStorage {
    /// Saves all notes, replacing existing data.
    func save(_ notes: [Note]) throws
    
    /// Loads all saved notes.
    func load() throws -> [Note]
}


// MARK: - In-Memory Storage

/// Simple in-memory storage implementation.
///
/// Data is lost when the app terminates.
/// Useful for testing and prototyping.
class InMemoryStorage: NoteStorage {
    private var notes: [Note] = []
    
    func save(_ notes: [Note]) throws {
        self.notes = notes
    }
    
    func load() throws -> [Note] {
        return notes
    }
}


// MARK: - Note Manager

/// The main service for managing notes.
///
/// Provides CRUD operations, search, filtering, and statistics.
/// Uses dependency injection for storage backend.
///
/// ## Usage
/// ```swift
/// let manager = NoteManager()
/// try manager.add(title: "My Note", content: "Content", tags: ["work"])
/// let results = manager.search(query: "work")
/// ```
class NoteManager {
    
    // MARK: - Properties
    
    private var notes: [Note] = []
    private var noteStorage: NoteStorage
    
    /// All notes in the collection.
    var allNotes: [Note] { notes }
    
    /// Total number of notes.
    var count: Int { notes.count }
    
    /// Whether the collection is empty.
    var isEmpty: Bool { notes.isEmpty }
    
    /// All notes marked as favourite.
    var favoriteNotes: [Note] {
        notes.filter { $0.isFavourite }
    }
    
    /// All unique tags across all notes.
    var allTags: Set<String> {
        notes.reduce(into: Set<String>()) { result, note in
            result.formUnion(note.tags)
        }
    }
    
    // MARK: - Initialization
    
    /// Creates a manager with the specified storage backend.
    ///
    /// - Parameter noteStorage: Storage implementation (default: in-memory).
    init(noteStorage: NoteStorage = InMemoryStorage()) {
        self.noteStorage = noteStorage
    }
    
    /// Persists all notes to storage.
    private func save() throws {
        try noteStorage.save(notes)
    }
    
    // MARK: - CRUD Operations
    
    /// Adds a new note.
    ///
    /// - Parameters:
    ///   - title: Note title (cannot be empty or whitespace-only).
    ///   - content: Note content (default: empty).
    ///   - tags: Set of tags (default: empty).
    /// - Returns: The created note.
    /// - Throws: `NoteError.emptyTitle` if title is blank.
    @discardableResult
    func add(title: String, content: String = "", tags: Set<String> = []) throws -> Note {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw NoteError.emptyTitle
        }
        
        let note = Note(title: title, content: content, tags: tags)
        notes.append(note)
        try save()
        
        return note
    }
    
    /// Retrieves a note by ID.
    ///
    /// - Parameter id: The note's unique identifier.
    /// - Returns: The note if found, nil otherwise.
    func get(id: UUID) -> Note? {
        notes.first { $0.id == id }
    }
    
    /// Updates an existing note.
    ///
    /// Only non-nil parameters are updated. Updates the `updatedAt` timestamp.
    ///
    /// - Parameters:
    ///   - id: The note's unique identifier.
    ///   - title: New title (optional).
    ///   - content: New content (optional).
    ///   - tags: New tags (optional).
    /// - Throws: `NoteError.notFound` if note doesn't exist.
    ///           `NoteError.emptyTitle` if new title is blank.
    func update(
        id: UUID,
        title: String? = nil,
        content: String? = nil,
        tags: Set<String>? = nil
    ) throws {
        guard let index = notes.firstIndex(where: { $0.id == id }) else {
            throw NoteError.notFound(id: id)
        }
        
        if let title = title {
            guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
                throw NoteError.emptyTitle
            }
            notes[index].title = title
        }
        
        if let content = content {
            notes[index].content = content
        }
        
        if let tags = tags {
            notes[index].tags = tags
        }
        
        notes[index].updatedAt = Date()
        try save()
    }
    
    /// Deletes a note by ID.
    ///
    /// - Parameter id: The note's unique identifier.
    /// - Throws: `NoteError.notFound` if note doesn't exist.
    func delete(id: UUID) throws {
        guard notes.firstIndex(where: { $0.id == id }) != nil else {
            throw NoteError.notFound(id: id)
        }
        
        notes.removeAll { $0.id == id }
        try save()
    }
    
    /// Toggles the favourite status of a note.
    ///
    /// - Parameter id: The note's unique identifier.
    /// - Throws: `NoteError.notFound` if note doesn't exist.
    func toggleFavorite(id: UUID) throws {
        guard let index = notes.firstIndex(where: { $0.id == id }) else {
            throw NoteError.notFound(id: id)
        }
        
        notes[index].isFavourite.toggle()
        notes[index].updatedAt = Date()
        
        try save()
    }
    
    // MARK: - Query Operations
    
    /// Searches notes by query string.
    ///
    /// Searches in title, content, and tags. Returns results with match type.
    ///
    /// - Parameter query: Search string (case-insensitive).
    /// - Returns: Array of SearchResult with match information.
    func search(query: String) -> [SearchResult] {
        guard !query.isEmpty else { return [] }
        
        let lowercasedQuery = query.lowercased()
        
        return notes.compactMap { note -> SearchResult? in
            var matchTypes: [SearchResult.MatchType] = []
            
            if note.title.lowercased().contains(lowercasedQuery) {
                matchTypes.append(.title)
            }
            
            if note.content.lowercased().contains(lowercasedQuery) {
                matchTypes.append(.content)
            }
            
            if note.tags.contains(where: { $0.lowercased().contains(lowercasedQuery) }) {
                matchTypes.append(.tag)
            }
            
            guard !matchTypes.isEmpty else { return nil }
            
            let matchType: SearchResult.MatchType = matchTypes.count > 1 ? .multiple : matchTypes[0]
            return SearchResult(note: note, matchType: matchType)
        }
    }
    
    /// Filters notes by a specific tag.
    ///
    /// - Parameter tag: Tag to filter by (exact match).
    /// - Returns: Notes containing the tag.
    func filter(by tag: String) -> [Note] {
        notes.filter { $0.tags.contains(tag) }
    }
    
    /// Returns notes sorted by the specified option.
    ///
    /// - Parameter option: Sorting criteria and direction.
    /// - Returns: Sorted array of notes.
    func sorted(option: NoteSortOption) -> [Note] {
        notes.sorted(by: option.comparator())
    }
    
    // MARK: - Bulk Operations
    
    /// Adds a tag to multiple notes.
    ///
    /// - Parameters:
    ///   - tag: Tag to add.
    ///   - noteIds: IDs of notes to tag.
    /// - Throws: `NoteError.notFound` if any note doesn't exist.
    func addTag(_ tag: String, to noteIds: [UUID]) throws {
        for id in noteIds {
            guard let index = notes.firstIndex(where: { $0.id == id }) else {
                throw NoteError.notFound(id: id)
            }
            
            notes[index].tags.insert(tag)
            notes[index].updatedAt = Date()
        }
        
        try save()
    }
    
    /// Deletes all notes.
    func deleteAll() throws {
        notes.removeAll()
        try save()
    }
    
    // MARK: - Statistics
    
    /// Computes aggregate statistics about the note collection.
    ///
    /// - Returns: Statistics including counts and tag usage.
    func statistics() -> NoteStatistics {
        NoteStatistics(
            totalNotes: notes.count,
            favoriteNotes: favoriteNotes.count,
            uniqueTags: allTags.count,
            averageContentLength: notes.isEmpty ? 0 : notes.map { $0.content.count }.reduce(0, +) / notes.count,
            mostUsedTags: getMostUsedTags(limit: 5)
        )
    }
    
    /// Gets the most frequently used tags.
    private func getMostUsedTags(limit: Int) -> [(tag: String, count: Int)] {
        var tagCounts: [String: Int] = [:]
        
        for note in notes {
            for tag in note.tags {
                tagCounts[tag, default: 0] += 1
            }
        }
        
        return tagCounts
            .map { (tag: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
            .prefix(limit)
            .map { $0 }
    }
    
    /// Reloads notes from storage.
    func reload() throws {
        notes = try noteStorage.load()
    }
}


// MARK: - Usage Demo

let manager = NoteManager()

// Add notes
do {
    try manager.add(
        title: "iOS Learning Day 1",
        content: "Started learning Swift fundamentals. Covered optionals, closures, and protocols.",
        tags: ["ios", "learning", "swift"]
    )
    
    try manager.add(
        title: "Project Ideas",
        content: "AI Notes app with semantic search and streaming responses",
        tags: ["ios", "ai", "project"]
    )
    
    try manager.add(
        title: "Meeting Notes",
        content: "Discussed roadmap for iOS transition. 12 weeks plan.",
        tags: ["career", "planning"]
    )
    
    try manager.add(
        title: "SwiftUI Tips",
        content: "@State, @Binding, @Observable - state management basics",
        tags: ["ios", "swiftui", "learning"]
    )
    
    print("✅ Added \(manager.count) notes")
} catch {
    print("❌ Error: \(error.localizedDescription)")
}


// Search
let results = manager.search(query: "ios")
print("\n🔍 Search 'ios': Found \(results.count) results")
for result in results {
    print("  - \(result.note.title) (match: \(result.matchType))")
}

// Filter by tag
let learningNotes = manager.filter(by: "learning")
print("\n📚 Notes tagged 'learning': \(learningNotes.count)")

// Sort
let sortedByTitle = manager.sorted(option: NoteSortOption.title(ascending: true))
print("\n📋 Sorted by title:")
sortedByTitle.forEach { print("  - \($0.title)") }

// Statistics
let stats = manager.statistics()
print("\n📊 Statistics:")
print("  Total notes: \(stats.totalNotes)")
print("  Unique tags: \(stats.uniqueTags)")
print("  Most used tags: \(stats.mostUsedTags.map { "\($0.tag)(\($0.count))" }.joined(separator: ", "))")

// Update
if let firstNote = manager.allNotes.first {
    do {
        try manager.toggleFavorite(id: firstNote.id)
        print("\n⭐ Toggled favorite for '\(firstNote.title)'")
        print("  Favorites count: \(manager.favoriteNotes.count)")
    } catch {
        print("❌ Error: \(error.localizedDescription)")
    }
}

// Error handling
do {
    try manager.add(title: "")  // Empty title
} catch NoteError.emptyTitle {
    print("\n✅ Correctly caught empty title error")
} catch {
    print("❌ Unexpected error: \(error)")
}

print("\n🎉 All operations completed successfully!")
