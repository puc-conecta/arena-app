import SwiftUI

struct ContentView: View {
    @Environment(ArenaStore.self) private var store

    var body: some View {
        @Bindable var store = store   // permite ligar a pilha de telas ao store

        NavigationStack(path: $store.caminho) {
            WelcomeView()
                // Para cada rota, qual tela abrir
                .navigationDestination(for: Rota.self) { rota in
                    switch rota {
                    case .explore:
                        ExploreView()
                    case .detalhe(let id):
                        DetalheView(id: id)
                    case .inscricao(let id):
                        InscricaoView(id: id)
                    case .pagamento(let id, let nome, let email):
                        PagamentoView(id: id, nome: nome, email: email)
                    case .confirmacao(let id):
                        ConfirmacaoView(id: id)
                    case .publicar:
                        PublicarView()
                    case .publicado(let id):
                        PublicadoView(id: id)
                    case .gerenciar:
                        GerenciarView()
                    }
                }
        }
        .tint(Color.arenaGreen)
    }
}

#Preview {
    ContentView()
        .environment(ArenaStore())
}
