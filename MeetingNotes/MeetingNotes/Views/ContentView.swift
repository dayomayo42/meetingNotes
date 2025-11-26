import SwiftUI

struct ContentView: View {
    @Environment(\.managedObjectContext) private var context
    @StateObject private var vm: NotesViewModel
    
    @State private var showingNewNote = false
    @State private var searchText = ""
    
    init() {
        let ctx = PersistenceController.shared.container.viewContext
        _vm = StateObject(wrappedValue: NotesViewModel(context: ctx))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(.systemBackground), Color(.secondarySystemBackground)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea(.all)
                
                if vm.notes.isEmpty && searchText.isEmpty {
                    emptyState
                } else {
                    notesList
                }
            }
            .navigationTitle("Заметки")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Поиск по заголовку и тексту")
            .onChange(of: searchText) { newValue in
                vm.searchText = newValue
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 4) {
                        Image(systemName: "briefcase.fill")
                            .foregroundColor(.accentColor)
                        Text("MeetingNotes")
                            .font(.subheadline).bold()
                            .foregroundColor(.secondary)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingNewNote = true
                    } label: {
                        Image(systemName: "square.and.pencil")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.accentColor, in: Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .sheet(isPresented: $showingNewNote) {
                NewNoteView()
            }
        }
    }
    
    private var notesList: some View {
        List {
            ForEach(vm.notes) { note in
                if searchText.isEmpty ||
                   note.title.localizedCaseInsensitiveContains(searchText) ||
                   (note.content ?? "").localizedCaseInsensitiveContains(searchText) {
                    NoteRowView(data: NoteRowData(note: note))
                        .listRowSeparator(.hidden)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                deleteNote(note)
                            } label: {
                                Label("Удалить", systemImage: "trash")
                            }
                        }
                        .background(
                            NavigationLink(destination: NoteDetailView(note: note)) {
                                EmptyView()
                            }
                            .opacity(0)
                        )
                }
            }
        }
        .listStyle(.plain)
    }
    
    private var filteredNotes: [Note] {
        if searchText.isEmpty {
            return vm.notes
        } else {
            return vm.notes.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                ($0.content ?? "").localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("Нет заметок")
                .font(.title2).bold()
            
            Text("Нажмите кнопку + чтобы создать первую заметку с совещания")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
    
    private func deleteNote(_ note: Note) {
        withAnimation(.spring()) {
            context.delete(note)
            do {
                try context.save()
            } catch {
                print("Ошибка при удалении: \(error)")
            }
        }
    }
}

struct NoteRowView: View {
    let data: NoteRowData
    
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Circle()
                .fill(Color.accentColor.opacity(0.2))
                .frame(width: 48, height: 48)
                .overlay(
                    Text(data.title.prefix(1).uppercased())
                        .font(.title2).bold()
                        .foregroundColor(.accentColor)
                )
            
            VStack(alignment: .leading, spacing: 6) {
                Text(data.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                if let content = data.content, !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(content)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                HStack {
                    Image(systemName: "calendar")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(data.createdAt, formatter: shortDateFormatter)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(data.createdAt, formatter: timeFormatter)
                        .font(.caption)
                        .foregroundColor(.secondary.opacity(0.7))
                }
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}

private func formattedDate(_ date: Date?) -> String {
    guard let date = date else { return "—" }
    return shortDateFormatter.string(from: date)
}

private func formattedTime(_ date: Date?) -> String {
    guard let date = date else { return "" }
    return timeFormatter.string(from: date)
}

private let shortDateFormatter: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "d MMM yyyy"
    f.locale = Locale.current
    return f
}()

private let timeFormatter: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "HH:mm"
    f.locale = Locale.current
    return f
}()
