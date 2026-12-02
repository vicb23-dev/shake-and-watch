//
//  Movie+CoreDataProperties.swift
//  CineMood
//
//  Created by Pedro Arturo on 27/11/26.
//
//

public import Foundation
public import CoreData


public typealias MovieCoreDataPropertiesSet = NSSet

extension Movie {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Movie> {
        return NSFetchRequest<Movie>(entityName: "Movie")
    }

    @NSManaged nonisolated public var id: UUID?
    @NSManaged nonisolated public var tmdbID: Int64
    @NSManaged nonisolated public var title: String?
    @NSManaged nonisolated public var synopsis: String?
    @NSManaged nonisolated public var genre: String?
    @NSManaged nonisolated public var releaseYear: Int16
    @NSManaged nonisolated public var duration: Int16
    @NSManaged nonisolated public var status: String?
    @NSManaged nonisolated public var rating: Double
    @NSManaged nonisolated public var review: String?
    @NSManaged nonisolated public var watchedDate: Date?
    @NSManaged nonisolated public var isFavorite: Bool
    @NSManaged nonisolated public var createdAt: Date?
    @NSManaged nonisolated public var posterData: Data?
    @NSManaged nonisolated public var personalPhotoData: Data?
    @NSManaged public var ownerEmail: String?

}

extension Movie : Identifiable {

}
