import SwiftUI

struct StationPickerView: View {
    let title: String
    let excluding: Station?
    let onPick: (Station) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var groupedStations: [(line: String, stations: [Station])] {
        let filtered = StationDatabase.all.filter {
            $0.id != excluding?.id &&
            (query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) || $0.nameJa.contains(query))
        }
        let lines = Array(Set(filtered.map(\.line))).sorted()
        return lines.map { line in (line: line, stations: filtered.filter { $0.line == line }) }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(groupedStations, id: \.line) { group in
                    Section(group.line) {
                        ForEach(group.stations) { station in
                            Button {
                                onPick(station)
                                dismiss()
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(station.name).foregroundStyle(.primary)
                                        Text(station.nameJa).font(.caption).foregroundStyle(Theme.subtitle)
                                    }
                                    Spacer()
                                }
                            }
                        }
                    }
                }
            }
            .searchable(text: $query, prompt: "Search stations")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
