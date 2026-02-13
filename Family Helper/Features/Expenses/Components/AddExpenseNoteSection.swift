import SwiftUI

struct AddExpenseNoteSection: View {
    @Binding var note: String

    var body: some View {
        Section("Note (optional)") {
            TextField("e.g. coffee with Alex", text: $note)
        }
    }
}
