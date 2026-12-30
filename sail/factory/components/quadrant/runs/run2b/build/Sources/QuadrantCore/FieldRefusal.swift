import Foundation

/// A typed value that would not be stored (AD-19), as the key of the text that says so and its values.
public struct FieldRefusal: Error, Equatable, Sendable {
    public var key: String
    public var values: [String: String]
    public init(_ key: String, _ values: [String: String] = [:]) {
        self.key = key
        self.values = values
    }

    static func hasControl(_ text: String, lineBreaksAllowed: Bool) -> Bool {
        text.unicodeScalars.contains { $0.properties.generalCategory == .control && !(lineBreaksAllowed && $0 == "\n") }
    }

    /// `fieldKey` names the field in the control character text.
    public static func title(_ text: String, fieldName: String) -> FieldRefusal? {
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return FieldRefusal("refuse.title.empty") }
        if text.contains(where: \.isNewline) { return FieldRefusal("refuse.title.lineBreak") }
        if hasControl(text, lineBreaksAllowed: false) { return FieldRefusal("refuse.control", ["field": fieldName]) }
        return text.count > TaskValidation.titleMax ? FieldRefusal("refuse.title.length") : nil
    }

    public static func description(_ text: String, fieldName: String) -> FieldRefusal? {
        if text.count > TaskValidation.descriptionMax { return FieldRefusal("refuse.description.length") }
        return hasControl(text, lineBreaksAllowed: true) ? FieldRefusal("refuse.control", ["field": fieldName]) : nil
    }

    public static func link(_ text: String, count: Int) -> FieldRefusal? {
        if text.count > TaskValidation.linkMax || count > TaskValidation.linksMax { return FieldRefusal("refuse.links.length") }
        return TaskValidation.isLink(text) ? nil : FieldRefusal("refuse.links.scheme")
    }

    public static func note(_ text: String, count: Int, fieldName: String) -> FieldRefusal? {
        if text.count > TaskValidation.noteMax || count > TaskValidation.notesMax { return FieldRefusal("refuse.notes.length") }
        return hasControl(text, lineBreaksAllowed: false) ? FieldRefusal("refuse.control", ["field": fieldName]) : nil
    }

    public static func subtask(_ text: String, count: Int, fieldName: String) -> FieldRefusal? {
        if text.count > TaskValidation.subtaskMax || count > TaskValidation.subtasksMax { return FieldRefusal("refuse.subtasks.length") }
        return hasControl(text, lineBreaksAllowed: false) ? FieldRefusal("refuse.control", ["field": fieldName]) : nil
    }

    public static func duration(_ minutes: Int) -> FieldRefusal? {
        (1...1440).contains(minutes) ? nil : FieldRefusal("refuse.duration.range")
    }
}
