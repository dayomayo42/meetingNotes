//
//  NewNoteView.swift
//  MeetingNotes
//
//  Created by violy on 25.11.2025.
//

import SwiftUI

struct NewNoteView: View {
    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var vm: NotesViewModel
    
    @State private var title = ""
    @State private var content = ""
    
    init() {
        let ctx = PersistenceController.shared.container.viewContext
        _vm = StateObject(wrappedValue: NotesViewModel(context: ctx))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Заголовок") {
                    TextField("Например: Совещание по проекту X", text: $title)
                }
                Section("Содержание") {
                    TextEditor(text: $content)
                        .frame(height: 300)
                }
            }
            .navigationTitle("Новая заметка")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        vm.addNote(title: title, content: content.isEmpty ? nil : content)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
