//
//  SearchView.swift
//  MeetingNotes
//
//  Created by violy on 25.11.2025.
//

import SwiftUI

struct SearchView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var context
    @StateObject private var vm: NotesViewModel
    
    init() {
        let ctx = PersistenceController.shared.container.viewContext
        _vm = StateObject(wrappedValue: NotesViewModel(context: ctx))
    }
    
    var body: some View {
        NavigationView {
            List {
                ForEach(vm.notes) { note in
                    NavigationLink(destination: NoteDetailView(note: note)) {
                        VStack(alignment: .leading) {
                            Text(note.title).font(.headline)
                            Text(DateFormatter.fullDateTime.string(from: note.createdAt))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .searchable(text: $vm.searchText, prompt: "Поиск по заголовку или содержимому")
            .navigationTitle("Поиск")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") { dismiss() }
                }
            }
        }
    }
}
