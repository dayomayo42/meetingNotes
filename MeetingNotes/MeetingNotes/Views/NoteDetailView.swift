//
//  NoteDetailView.swift
//  MeetingNotes
//
//  Created by violy on 25.11.2025.
//

import SwiftUI

struct NoteDetailView: View {
    @ObservedObject var note: Note
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var context
    
    @State private var isEditing = false
    @State private var editedTitle: String
    @State private var editedContent: String
    
    @State private var fileURL: URL?
    
    init(note: Note) {
        self.note = note
        _editedTitle = State(initialValue: note.title)
        _editedContent = State(initialValue: note.content ?? "")
    }
    
    var body: some View {
        Form {
            // ... (весь твой предыдущий код Form без изменений)
            if isEditing {
                Section("Заголовок") {
                    TextField("Заголовок", text: $editedTitle)
                }
                Section("Содержание") {
                    TextEditor(text: $editedContent)
                        .frame(minHeight: 300)
                }
            } else {
                Section("Заголовок") {
                    Text(note.title)
                        .font(.title2).bold()
                }
                
                Section("Дата создания") {
                    Label {
                        Text(note.createdAt, style: .date)
                        Text(note.createdAt, style: .time)
                    } icon: {
                        Image(systemName: "calendar")
                    }
                    .foregroundColor(.secondary)
                }
                
                if let content = note.content, !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Section("Содержание") {
                        Text(content)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 8)
                    }
                }
            }
        }
        .navigationTitle(isEditing ? "Редактирование" : "Заметка")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if !isEditing {
                    Button {
                        withAnimation { isEditing = true }
                    } label: {
                        Image(systemName: "pencil")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.accentColor)
                            .symbolEffect(.pulse, value: isEditing)
                    }
                    .accessibilityLabel("Редактировать")
                } else {
                    Button("Готово") {
                        note.title = editedTitle
                        note.content = editedContent.isEmpty ? nil : editedContent
                        note.updatedAt = Date()
                        try? context.save()
                        withAnimation { isEditing = false }
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(.accentColor)
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    prepareAndShareNote()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.title3)
                        .fontWeight(.semibold)
                }
            }
        }
        .onChange(of: fileURL) { url in
            if let url = url {
                presentShareSheet(with: url)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    fileURL = nil
                }
            }
        }
        .onDisappear {
            if let url = fileURL {
                try? FileManager.default.removeItem(at: url)
            }
        }
    }
    
    private func prepareAndShareNote() {
        let dateString = DateFormatter.fullDateTime.string(from: note.createdAt)
        let safeTitle = note.title
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: ":", with: "-")
        
        let content = """
        \(note.title)
        
        Создано: \(dateString)
        
        ──────────────────────────────
        
        \(note.content ?? "")
        
        —
        Заметки с совещаний · iOS
        """
        
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(safeTitle).txt")
        
        do {
            try content.write(to: tempURL, atomically: true, encoding: .utf8)
            fileURL = tempURL
        } catch {
            print("Ошибка создания файла: \(error)")
        }
    }
    
    private func presentShareSheet(with url: URL) {
        guard let rootVC = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first?.windows.first?.rootViewController else {
            return
        }
        
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        
        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = rootVC.view
            popover.sourceRect = CGRect(x: rootVC.view.bounds.midX, y: rootVC.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        rootVC.present(activityVC, animated: true)
    }
}
