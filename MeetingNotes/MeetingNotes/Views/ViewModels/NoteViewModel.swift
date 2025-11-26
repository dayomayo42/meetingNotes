//
//  NoteViewModel.swift
//  MeetingNotes
//
//  Created by violy on 25.11.2025.
//

import Foundation
import CoreData
import Combine

class NotesViewModel: ObservableObject {
    @Published var notes: [Note] = []
    @Published var searchText = ""
    
    private let context: NSManagedObjectContext
    private var cancellables = Set<AnyCancellable>()
    
    init(context: NSManagedObjectContext) {
        self.context = context
        fetchNotes()
        
        $searchText
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
        
        NotificationCenter.default.publisher(for: .NSManagedObjectContextObjectsDidChange, object: context)
            .sink { [weak self] _ in
                self?.fetchNotes()
            }
            .store(in: &cancellables)
    }
    
    func fetchNotes() {
        let request: NSFetchRequest<Note> = Note.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Note.createdAt, ascending: false)]
        
        if !searchText.isEmpty {
            let predicate = NSPredicate(format: "title CONTAINS[cd] %@ OR content CONTAINS[cd] %@", searchText, searchText)
            request.predicate = predicate
        }
        
        do {
            notes = try context.fetch(request)
        } catch {
            print("Ошибка загрузки: \(error)")
        }
    }
    
    func addNote(title: String, content: String?) {
        let note = Note(context: context, title: title, content: content)
        saveContext()
    }
    
    func updateNote(_ note: Note, title: String, content: String?) {
        note.update(title: title, content: content)
        saveContext()
    }
    
    func deleteNotes(_ notesToDelete: [Note]) {
        notesToDelete.forEach { context.delete($0) }
        saveContext()
    }
    
    func shouldShowNote(_ note: Note) -> Bool {
        if searchText.isEmpty { return true }
        return note.title.localizedCaseInsensitiveContains(searchText) ||
        (note.content ?? "").localizedCaseInsensitiveContains(searchText)
    }
    
    private func saveContext() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("Ошибка сохранения: \(error)")
        }
    }
}
