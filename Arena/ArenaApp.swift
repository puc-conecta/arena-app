import SwiftUI

@main
struct ArenaApp: App {
    @State private var store = ArenaStore()   // cria a "memória" do app uma vez só

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)            // entrega o store para todas as telas
        }
    }
}
