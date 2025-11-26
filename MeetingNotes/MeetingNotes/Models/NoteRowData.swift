//
//  NoteRowData.swift
//  MeetingNotes
//
//  Created by violy on 25.11.2025.
//

import Foundation

struct NoteRowData: Identifiable {
    let id: Int
    let title: String
    let content: String?
    let createdAt: Date
    
    init(note: Note) {
        self.id = note.objectID.uriRepresentation().absoluteString.hashValue
        self.title = note.title
        self.content = note.content
        self.createdAt = note.createdAt
    }
}
