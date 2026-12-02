import Foundation
import CoreData

@objc(Movie)
public class Movie: NSManagedObject {
    public override func awakeFromInsert() {
        super.awakeFromInsert()
        self.ownerEmail = UserDefaults.standard.string(forKey: "currentUserEmail") ?? ""
    }
}
