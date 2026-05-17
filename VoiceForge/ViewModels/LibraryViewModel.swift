import Foundation

@MainActor
final class LibraryViewModel: ObservableObject {
    @Published var compositions: [Composition] = []

    private let key = "vf_compositions_v1"

    init() { load() }

    func save(_ composition: Composition) {
        if let idx = compositions.firstIndex(where: { $0.id == composition.id }) {
            compositions[idx] = composition
        } else {
            compositions.insert(composition, at: 0)
        }
        persist()
    }

    func delete(at offsets: IndexSet) {
        compositions.remove(atOffsets: offsets)
        persist()
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(compositions) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let saved = try? JSONDecoder().decode([Composition].self, from: data) else { return }
        compositions = saved
    }
}
