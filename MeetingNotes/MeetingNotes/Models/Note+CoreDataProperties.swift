//
//  Note+CoreDataProperties.swift
//  MeetingNotes
//
//  Created by violy on 25.11.2025.
//

import Foundation
import CoreData

extension Note {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Note> {
        return NSFetchRequest<Note>(entityName: "Note")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var title: String
    @NSManaged public var content: String?
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
}

extension Note {
    convenience init(context: NSManagedObjectContext,
                     title: String,
                     content: String? = nil) {
        self.init(context: context)
        self.id = UUID()
        self.title = title
        self.content = content
        let now = Date()
        self.createdAt = now
        self.updatedAt = now
    }
    
    func update(title: String, content: String?) {
        self.title = title
        self.content = content
        self.updatedAt = Date()
    }
}
