import SwiftUI

// MARK: - Cores do Figma
extension Color {
    static let arenaCream   = Color(red: 250/255, green: 245/255, blue: 234/255) // fundo
    static let arenaGreen   = Color(red: 15/255,  green: 61/255,  blue: 46/255)  // títulos
    static let arenaOrange  = Color(red: 232/255, green: 121/255, blue: 58/255)  // botões
    static let arenaInk     = Color(red: 23/255,  green: 36/255,  blue: 33/255)  // texto escuro
    static let arenaMint    = Color(red: 228/255, green: 240/255, blue: 231/255) // etiquetas
    static let arenaPending = Color(red: 154/255, green: 90/255,  blue: 30/255)  // "Pending"
}

// MARK: - Tipos de dados

// Aula ou evento
enum TipoAtividade: String, CaseIterable {
    case aula = "Class"
    case evento = "Event"
}

// Uma pessoa inscrita numa atividade
struct Inscricao: Identifiable {
    let id = UUID()
    var nome: String
    var email: String
    var confirmada: Bool
    var paga: Bool
    var criadaEm: Date = Date()
}

// Uma aula ou evento
struct Atividade: Identifiable {
    let id = UUID()
    var nome: String
    var tipo: TipoAtividade
    var esporte: String
    var nivel: String
    var data: String
    var horario: String
    var horaCurta: String
    var local: String
    var preco: Int
    var vagasTotal: Int
    var organizador: String
    var email: String
    var soloFriendly: Bool
    var imagem: String?
    var inscricoes: [Inscricao] = []

    // Propriedades calculadas: o valor é recalculado sempre que alguém lê
    var vagasRestantes: Int { max(vagasTotal - inscricoes.count, 0) }
    var precoTexto: String { preco == 0 ? "Free" : "R$ \(preco)" }
}

// Todas as telas para onde dá para navegar
enum Rota: Hashable {
    case explore
    case detalhe(UUID)
    case inscricao(UUID)
    case pagamento(UUID, String, String)
    case confirmacao(UUID)
    case publicar
    case publicado(UUID)
    case gerenciar
}

// MARK: - Store: a "memória" do app, compartilhada por todas as telas
@Observable
final class ArenaStore {
    var caminho: [Rota] = []                 // pilha de telas abertas
    var atividades: [Atividade] = exemplosIniciais

    func atividade(_ id: UUID) -> Atividade? {
        atividades.first { $0.id == id }
    }

    func publicar(_ nova: Atividade) {
        atividades.insert(nova, at: 0)       // entra no topo do Explore
    }

    func inscrever(nome: String, email: String, em id: UUID) {
        if let i = atividades.firstIndex(where: { $0.id == id }) {
            atividades[i].inscricoes.append(
                Inscricao(nome: nome, email: email, confirmada: true, paga: true)
            )
        }
    }

    // Navegação
    func ir(_ rota: Rota) { caminho.append(rota) }
    func voltar() { if !caminho.isEmpty { caminho.removeLast() } }
    func irParaInicio() { caminho.removeAll() }
}

// MARK: - Dados de exemplo
private func horasAtras(_ h: Double) -> Date {
    Date().addingTimeInterval(-h * 3600)
}

let exemplosIniciais: [Atividade] = [
    Atividade(
        nome: "Beach volleyball class", tipo: .aula, esporte: "Volleyball", nivel: "Beginner",
        data: "Saturday, November 28", horario: "7:00–8:00 PM", horaCurta: "7:00 PM",
        local: "Posto 10, Ipanema", preco: 30, vagasTotal: 12,
        organizador: "Mariana Costa", email: "marina@example.com",
        soloFriendly: true, imagem: "volei",
        inscricoes: [
            Inscricao(nome: "Lucas Silva",  email: "lucas@example.com", confirmada: true,  paga: true,  criadaEm: horasAtras(30)),
            Inscricao(nome: "Ana Souza",    email: "ana@example.com",   confirmada: true,  paga: true,  criadaEm: horasAtras(26)),
            Inscricao(nome: "Pedro Lima",   email: "pedro@example.com", confirmada: true,  paga: true,  criadaEm: horasAtras(20)),
            Inscricao(nome: "Julia Rocha",  email: "julia@example.com", confirmada: true,  paga: true,  criadaEm: horasAtras(15)),
            Inscricao(nome: "Rafael Costa", email: "rafa@example.com",  confirmada: true,  paga: true,  criadaEm: horasAtras(10)),
            Inscricao(nome: "Carla Dias",   email: "carla@example.com", confirmada: true,  paga: true,  criadaEm: horasAtras(6)),
            Inscricao(nome: "Jamie Lee",    email: "jamie@example.com", confirmada: false, paga: false, criadaEm: horasAtras(2)),
            Inscricao(nome: "Alex Morgan",  email: "alex@example.com",  confirmada: true,  paga: true,  criadaEm: horasAtras(1))
        ]
    ),
    Atividade(
        nome: "PUC group run", tipo: .evento, esporte: "Running", nivel: "Beginner",
        data: "Sunday, November 29", horario: "7:00–8:00 AM", horaCurta: "7:00 AM",
        local: "Lagoa", preco: 0, vagasTotal: 20,
        organizador: "PUC Running Club", email: "run@example.com",
        soloFriendly: true, imagem: "corrida",
        inscricoes: [
            Inscricao(nome: "Bruno Alves",  email: "bruno@example.com",  confirmada: true, paga: true, criadaEm: horasAtras(48)),
            Inscricao(nome: "Marta Reis",   email: "marta@example.com",  confirmada: true, paga: true, criadaEm: horasAtras(44)),
            Inscricao(nome: "Diego Nunes",  email: "diego@example.com",  confirmada: true, paga: true, criadaEm: horasAtras(40)),
            Inscricao(nome: "Sofia Prado",  email: "sofia@example.com",  confirmada: true, paga: true, criadaEm: horasAtras(36)),
            Inscricao(nome: "Tom Becker",   email: "tom@example.com",    confirmada: true, paga: true, criadaEm: horasAtras(32))
        ]
    )
]
