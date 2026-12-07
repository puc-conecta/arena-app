import SwiftUI

// MARK: - 7. Publicar aula ou evento
struct PublicarView: View {
    @Environment(ArenaStore.self) private var store

    // Cada campo do formulário guarda o que foi digitado
    @State private var tipo: TipoAtividade = .aula
    @State private var nome = ""
    @State private var esporte = ""
    @State private var nivel = ""
    @State private var dataHora = ""
    @State private var local = ""
    @State private var preco = ""
    @State private var vagas = ""
    @State private var organizador = ""
    @State private var organizacao = ""
    @State private var email = ""
    @State private var semParceiro = true

    // O botão Publish só ativa com o mínimo preenchido
    var podePublicar: Bool {
        !nome.isEmpty && !local.isEmpty && (Int(vagas) ?? 0) > 0 && email.contains("@")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Arena")
                        .font(.headline)
                        .foregroundStyle(Color.arenaGreen)
                    Spacer()
                    Button("Manage registrations") { store.ir(.gerenciar) }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.arenaGreen)
                }

                BotaoVoltar(texto: "Back to home") { store.irParaInicio() }

                Text("List a class or event")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color.arenaGreen)

                // Seletor Class / Event
                HStack(spacing: 10) {
                    ForEach(TipoAtividade.allCases, id: \.self) { t in
                        Button { tipo = t } label: {
                            Text(t.rawValue)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(tipo == t ? Color.white : Color.arenaInk)
                                .frame(maxWidth: .infinity, minHeight: 38)
                                .background(tipo == t ? Color.arenaGreen : Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .overlay(RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.3)))
                        }
                    }
                }

                CampoTexto(rotulo: "Activity name", exemplo: "Beach volleyball class", texto: $nome)

                HStack(alignment: .top, spacing: 10) {
                    CampoTexto(rotulo: "Sport", exemplo: "Volleyball", texto: $esporte)
                    CampoTexto(rotulo: "Level", exemplo: "Beginner", texto: $nivel)
                }

                CampoTexto(rotulo: "Date & time", exemplo: "November 28 · 7:00–8:00 PM", texto: $dataHora)
                CampoTexto(rotulo: "Meeting point", exemplo: "Posto 10, Ipanema", texto: $local)

                HStack(alignment: .top, spacing: 10) {
                    CampoTexto(rotulo: "Price per person (R$)", exemplo: "30",
                               texto: $preco, teclado: .numberPad)
                    CampoTexto(rotulo: "Total spots", exemplo: "12",
                               texto: $vagas, teclado: .numberPad)
                }

                HStack(alignment: .top, spacing: 10) {
                    CampoTexto(rotulo: "Organizer name", exemplo: "Marina Costa", texto: $organizador)
                    CampoTexto(rotulo: "Organization (optional)", exemplo: "—", texto: $organizacao)
                }

                CampoTexto(rotulo: "Contact email", exemplo: "marina@example.com",
                           texto: $email, teclado: .emailAddress)

                // Checkbox
                Button { semParceiro.toggle() } label: {
                    HStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(Color.arenaMint)
                                .frame(width: 20, height: 20)
                            if semParceiro {
                                Image(systemName: "checkmark")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(Color.arenaGreen)
                            }
                        }
                        Text("People can join without a partner")
                            .font(.caption)
                            .foregroundStyle(Color.arenaInk)
                    }
                }

                BotaoPrincipal(titulo: "Publish", ativo: podePublicar) {
                    publicar()
                }
                .padding(.top, 8)
            }
            .padding(20)
        }
        .telaArena()
    }

    // Cria a atividade nova a partir do formulário e salva no store
    func publicar() {
        // Separa "November 28 · 7:00–8:00 PM" em data e horário
        let partes = dataHora.components(separatedBy: "·")
        let data = partes.first?.trimmingCharacters(in: .whitespaces) ?? dataHora
        let horario = partes.count > 1 ? partes[1].trimmingCharacters(in: .whitespaces) : ""
        let horaCurta = horario.components(separatedBy: "–").first ?? horario

        let nova = Atividade(
            nome: nome,
            tipo: tipo,
            esporte: esporte.isEmpty ? "Sport" : esporte,
            nivel: nivel.isEmpty ? "All levels" : nivel,
            data: data,
            horario: horario,
            horaCurta: horaCurta,
            local: local,
            preco: Int(preco) ?? 0,
            vagasTotal: Int(vagas) ?? 0,
            organizador: organizador.isEmpty ? "Organizer" : organizador,
            email: email,
            soloFriendly: semParceiro,
            imagem: nil
        )
        store.publicar(nova)
        store.ir(.publicado(nova.id))
    }
}

// MARK: - 8. Confirmação de publicação
struct PublicadoView: View {
    @Environment(ArenaStore.self) private var store
    let id: UUID

    var body: some View {
        if let a = store.atividade(id) {
            VStack(spacing: 14) {
                CirculoCheck()
                    .padding(.top, 40)

                Text(a.tipo == .aula ? "Your class is published!" : "Your event is published!")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.arenaGreen)
                    .multilineTextAlignment(.center)

                CardBranco {
                    Text(a.nome).font(.subheadline.weight(.bold))
                    Text(a.data).font(.caption)
                    Text(a.horario).font(.caption)
                    Text(a.local).font(.caption)
                }

                BotaoPrincipal(titulo: "View registrations") {
                    store.ir(.gerenciar)
                }

                BotaoVoltar(texto: "Back to listing form") { store.voltar() }
            }
            .padding(20)
            .telaArena()
        }
    }
}

// MARK: - 9. Gerenciar inscrições

// Uma inscrição junto com o nome da atividade dela
struct ItemRecente: Identifiable {
    let id: UUID
    let atividade: String
    let inscricao: Inscricao
}

struct GerenciarView: View {
    @Environment(ArenaStore.self) private var store

    // Junta as inscrições de todas as atividades, das mais novas para as mais antigas
    var recentes: [ItemRecente] {
        let todas = store.atividades.flatMap { a in
            a.inscricoes.map { ItemRecente(id: $0.id, atividade: a.nome, inscricao: $0) }
        }
        return todas.sorted { $0.inscricao.criadaEm > $1.inscricao.criadaEm }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                BotaoVoltar(texto: "Back to home") { store.irParaInicio() }

                Text("Manage registrations")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color.arenaGreen)

                // Um card de ocupação por atividade
                ForEach(store.atividades) { a in
                    CardBranco {
                        Text(a.nome).font(.subheadline.weight(.bold))
                        Text("\(a.inscricoes.count) of \(a.vagasTotal) spots filled")
                            .font(.caption)
                        ProgressView(value: Double(min(a.inscricoes.count, a.vagasTotal)),
                                     total: Double(max(a.vagasTotal, 1)))
                            .tint(Color.arenaGreen)
                        Text("\(a.vagasRestantes) spots left")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.arenaGreen)
                    }
                }

                Text("Recent registrations")
                    .font(.headline)
                    .foregroundStyle(Color.arenaGreen)
                    .padding(.top, 8)

                // As 10 inscrições mais recentes
                ForEach(Array(recentes.prefix(10))) { item in
                    CardBranco {
                        Text(item.inscricao.nome)
                            .font(.subheadline.weight(.bold))
                        Text(item.atividade)
                            .font(.caption2)
                            .foregroundStyle(.gray)
                        Text(item.inscricao.confirmada ? "Registration: Confirmed" : "Registration: Pending")
                            .font(.caption)
                            .foregroundStyle(item.inscricao.confirmada ? Color.arenaGreen : Color.arenaPending)
                        Text(item.inscricao.paga ? "Payment: Paid" : "Payment: Pending")
                            .font(.caption)
                            .foregroundStyle(item.inscricao.paga ? Color.arenaGreen : Color.arenaPending)
                    }
                }
            }
            .padding(20)
        }
        .telaArena()
    }
}
