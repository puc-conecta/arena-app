import SwiftUI

// MARK: - 1. Welcome
struct WelcomeView: View {
    @Environment(ArenaStore.self) private var store   // acesso à "memória" do app

    var body: some View {
        VStack(spacing: 8) {
            Spacer()
            LogoArena()
                .frame(width: 230)
                .padding(.bottom, 24)

            Text("Play in Rio.")
                .font(.system(size: 44, weight: .heavy))
                .fontWidth(.condensed)
                .foregroundStyle(Color.arenaInk)

            Text("Meet new people.")
                .font(.subheadline)
                .foregroundStyle(Color.arenaInk)

            HStack(spacing: 12) {
                Button { store.ir(.explore) } label: {
                    botao("Find a class or event", fundo: .arenaOrange, cor: .arenaInk)
                }
                Button { store.ir(.publicar) } label: {
                    botao("List a class or event", fundo: .arenaInk, cor: .arenaOrange)
                }
            }
            .padding(.top, 32)
            Spacer()
        }
        .padding(24)
        .telaArena()
    }

    // Função auxiliar que desenha os dois botões grandes
    func botao(_ texto: String, fundo: Color, cor: Color) -> some View {
        Text(texto)
            .font(.subheadline.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(cor)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(fundo)
            .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}

// MARK: - 2. Explore
struct ExploreView: View {
    @Environment(ArenaStore.self) private var store
    @State private var filtro = "All"                 // @State: valor que pertence a esta tela
    let filtros = ["All", "Events", "Classes"]

    // Lista filtrada conforme o botão escolhido
    var lista: [Atividade] {
        switch filtro {
        case "Events": return store.atividades.filter { $0.tipo == .evento }
        case "Classes": return store.atividades.filter { $0.tipo == .aula }
        default: return store.atividades
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                BotaoVoltar(texto: "Back to home") { store.irParaInicio() }

                Text("Arena")
                    .font(.headline)
                    .foregroundStyle(Color.arenaGreen)

                Text("Explore activities")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Color.arenaGreen)

                // Filtros All / Events / Classes
                HStack(spacing: 8) {
                    ForEach(filtros, id: \.self) { f in
                        Button { filtro = f } label: {
                            Text(f)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(filtro == f ? Color.white : Color.arenaInk)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 7)
                                .background(filtro == f ? Color.arenaInk : Color.clear)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(Color.arenaInk, lineWidth: 1))
                        }
                    }
                }

                // Um card para cada atividade
                ForEach(lista) { atividade in
                    Button { store.ir(.detalhe(atividade.id)) } label: {
                        CardAtividade(atividade: atividade)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
        .telaArena()
    }
}

// Card de uma atividade na lista do Explore
struct CardAtividade: View {
    let atividade: Atividade

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FotoAtividade(atividade: atividade)

            VStack(alignment: .leading, spacing: 6) {
                Text(atividade.nome)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.arenaInk)
                Text("\(atividade.horaCurta) · \(atividade.local)")
                    .font(.caption)
                    .foregroundStyle(Color.arenaInk)
                HStack(spacing: 6) {
                    if atividade.soloFriendly {
                        Tag(texto: "Solo friendly")
                    }
                    Tag(texto: "\(atividade.nivel) friendly")
                }
                HStack {
                    Text(atividade.precoTexto)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color.arenaInk)
                    Spacer()
                    Text("\(atividade.vagasRestantes) spots left")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.arenaGreen)
                }
            }
            .padding(12)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - 3. Detalhes da atividade
struct DetalheView: View {
    @Environment(ArenaStore.self) private var store
    let id: UUID
    @State private var mostrarContato = false

    var body: some View {
        if let a = store.atividade(id) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    BotaoVoltar(texto: "Back to explore") { store.voltar() }

                    FotoAtividade(atividade: a, altura: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 14))

                    Text(a.nome)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Color.arenaGreen)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)

                    HStack(spacing: 6) {
                        if a.soloFriendly {
                            Tag(texto: "Solo friendly")
                        }
                        Tag(texto: "\(a.nivel) friendly")
                    }
                    .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 10) {
                        LinhaInfo(icone: "mappin.and.ellipse", texto: a.local)
                        LinhaInfo(icone: "calendar", texto: a.data)
                        LinhaInfo(icone: "clock", texto: a.horario)
                        LinhaInfo(icone: "tag", texto: a.preco == 0 ? "Free" : "R$ \(a.preco) per person")
                    }
                    .padding(.top, 8)

                    Text("\(a.vagasRestantes) spots left")
                        .font(.headline)
                        .foregroundStyle(Color.arenaGreen)

                    Divider()

                    LinhaInfo(icone: "person", texto: "Hosted by \(a.organizador)")
                    BotaoContato { mostrarContato = true }

                    BotaoPrincipal(titulo: a.vagasRestantes > 0 ? "Join" : "Full",
                                   ativo: a.vagasRestantes > 0) {
                        store.ir(.inscricao(a.id))
                    }
                    .padding(.top, 12)
                }
                .padding(20)
            }
            .telaArena()
            .sheet(isPresented: $mostrarContato) {
                ContatoView(atividade: a)
            }
        }
    }
}

// MARK: - 4. Inscrição
struct InscricaoView: View {
    @Environment(ArenaStore.self) private var store
    let id: UUID
    @State private var nome = ""
    @State private var email = ""

    // Só deixa continuar com nome preenchido e email com "@"
    var podeContinuar: Bool {
        !nome.trimmingCharacters(in: .whitespaces).isEmpty && email.contains("@")
    }

    var body: some View {
        if let a = store.atividade(id) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    BotaoVoltar(texto: "Back to class") { store.voltar() }

                    Text(a.tipo == .aula ? "Register for this class" : "Register for this event")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color.arenaGreen)

                    CardBranco {
                        Text(a.nome).font(.subheadline.weight(.bold))
                        Text("\(a.horaCurta) · \(a.local)").font(.caption)
                        Tag(texto: a.preco == 0 ? "Free" : "R$ \(a.preco) per person")
                    }

                    CampoTexto(rotulo: "Full name", exemplo: "Alex Morgan", texto: $nome)
                    CampoTexto(rotulo: "Email", exemplo: "alex@example.com",
                               texto: $email, teclado: .emailAddress)

                    BotaoPrincipal(titulo: "Continue to payment", ativo: podeContinuar) {
                        store.ir(.pagamento(a.id, nome, email))
                    }
                    .padding(.top, 8)
                }
                .padding(20)
            }
            .telaArena()
        }
    }
}

// MARK: - 5. Pagamento
struct PagamentoView: View {
    @Environment(ArenaStore.self) private var store
    let id: UUID
    let nome: String
    let email: String

    var body: some View {
        if let a = store.atividade(id) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    BotaoVoltar(texto: "Back to class") { store.voltar() }

                    Text("Payment")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color.arenaGreen)

                    CardBranco {
                        Text(a.nome).font(.subheadline.weight(.bold))
                        Text("\(a.data) · \(a.horario)").font(.caption)
                        Text(a.local).font(.caption)
                        Divider().padding(.vertical, 4)
                        HStack {
                            Text("Total").font(.subheadline.weight(.semibold))
                            Spacer()
                            Text(a.precoTexto).font(.subheadline.weight(.bold))
                        }
                    }

                    Text("Your spot is confirmed after payment")
                        .font(.caption)
                        .foregroundStyle(.gray)

                    BotaoPrincipal(titulo: a.preco == 0 ? "Confirm spot" : "Pay R$ \(a.preco)") {
                        store.inscrever(nome: nome, email: email, em: a.id)  // salva a inscrição
                        store.ir(.confirmacao(a.id))
                    }
                }
                .padding(20)
            }
            .telaArena()
        }
    }
}

// MARK: - 6. Confirmação da inscrição
struct ConfirmacaoView: View {
    @Environment(ArenaStore.self) private var store
    @Environment(\.openURL) private var openURL       // permite abrir links
    let id: UUID
    @State private var mostrarContato = false

    var body: some View {
        if let a = store.atividade(id) {
            ScrollView {
                VStack(spacing: 14) {
                    CirculoCheck()
                        .padding(.top, 30)

                    Text("You're in!")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color.arenaGreen)

                    Text(a.preco == 0 ? "Spot confirmed" : "Payment received · R$ \(a.preco)")
                        .font(.caption)
                        .foregroundStyle(Color.arenaInk)

                    CardBranco {
                        Text(a.nome).font(.subheadline.weight(.bold))
                        Text(a.data).font(.caption)
                        Text(a.horario).font(.caption)
                        Text(a.local).font(.caption)
                        BotaoContato { mostrarContato = true }
                            .padding(.top, 4)
                    }

                    BotaoPrincipal(titulo: "Add to Google Calendar") {
                        if let url = linkCalendario(a) {
                            openURL(url)
                        }
                    }

                    BotaoVoltar(texto: "Back to home") { store.irParaInicio() }
                }
                .padding(20)
            }
            .telaArena()
            .sheet(isPresented: $mostrarContato) {
                ContatoView(atividade: a)
            }
        }
    }

    // Monta o link do Google Agenda com o nome e o local da atividade
    func linkCalendario(_ a: Atividade) -> URL? {
        var partes = URLComponents(string: "https://calendar.google.com/calendar/render")
        partes?.queryItems = [
            URLQueryItem(name: "action", value: "TEMPLATE"),
            URLQueryItem(name: "text", value: a.nome),
            URLQueryItem(name: "location", value: a.local),
            URLQueryItem(name: "details", value: "\(a.data) · \(a.horario)")
        ]
        return partes?.url
    }
}
