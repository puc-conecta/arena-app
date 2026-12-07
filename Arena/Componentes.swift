import SwiftUI

// Botão laranja principal ("Join", "Publish", "Pay"...)
struct BotaoPrincipal: View {
    let titulo: String
    var ativo: Bool = true
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Text(titulo)
                .font(.headline)
                .foregroundStyle(Color.arenaInk)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(Color.arenaOrange)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .disabled(!ativo)              // não deixa tocar se não estiver ativo
        .opacity(ativo ? 1 : 0.5)      // fica meio apagado quando inativo
    }
}

// Etiqueta verde ("Solo friendly", "Beginner friendly")
struct Tag: View {
    let texto: String

    var body: some View {
        Text(texto)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(Color.arenaGreen)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.arenaMint)
            .clipShape(Capsule())
    }
}

// Card branco que recebe qualquer conteúdo dentro
struct CardBranco<Conteudo: View>: View {
    @ViewBuilder let conteudo: Conteudo

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            conteudo
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// Campo de texto com rótulo em cima
struct CampoTexto: View {
    let rotulo: String
    let exemplo: String
    @Binding var texto: String          // @Binding: o valor pertence à tela que usa o campo
    var teclado: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(rotulo)
                .font(.caption)
                .foregroundStyle(Color.arenaInk)
            TextField(exemplo, text: $texto)
                .keyboardType(teclado)
                .textInputAutocapitalization(teclado == .emailAddress ? .never : .sentences)
                .autocorrectionDisabled(teclado == .emailAddress)
                .font(.subheadline)
                .padding(10)
                .background(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3))
                )
        }
    }
}

// "‹ Back to ..." pequeno e verde
struct BotaoVoltar: View {
    let texto: String
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Text("‹ \(texto)")
                .font(.caption.weight(.medium))
                .foregroundStyle(Color.arenaGreen)
        }
    }
}

// Linha com ícone + texto (local, data, horário...)
struct LinhaInfo: View {
    let icone: String
    let texto: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icone)
                .foregroundStyle(.gray)
                .frame(width: 20)
            Text(texto)
                .font(.subheadline)
                .foregroundStyle(Color.arenaInk)
        }
    }
}

// Link verde "Contact organizer"
struct BotaoContato: View {
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            HStack(spacing: 10) {
                Image(systemName: "envelope")
                    .frame(width: 20)
                Text("Contact organizer")
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(Color.arenaGreen)
        }
    }
}

// Círculo verde-claro com check (telas de confirmação)
struct CirculoCheck: View {
    var body: some View {
        Image(systemName: "checkmark")
            .font(.system(size: 26, weight: .bold))
            .foregroundStyle(Color.arenaGreen)
            .frame(width: 68, height: 68)
            .background(Color.arenaMint)
            .clipShape(Circle())
    }
}

// Foto da atividade. Sem foto nos Assets, mostra um gradiente com ícone.
struct FotoAtividade: View {
    let atividade: Atividade
    var altura: CGFloat = 120

    var icone: String {
        switch atividade.esporte {
        case "Volleyball": return "volleyball.fill"
        case "Running": return "figure.run"
        default: return "sportscourt.fill"
        }
    }

    var body: some View {
        if let nome = atividade.imagem, UIImage(named: nome) != nil {
            Image(nome)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: altura)
                .clipped()
        } else {
            ZStack {
                LinearGradient(colors: [Color.arenaGreen, Color.arenaOrange],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                Image(systemName: icone)
                    .font(.system(size: 40))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: altura)
        }
    }
}

// Janela "Contact organizer"
struct ContatoView: View {
    let atividade: Atividade
    @Environment(\.dismiss) private var dismiss   // permite fechar a janela

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Contact organizer")
                .font(.headline)
                .foregroundStyle(Color.arenaGreen)
            Text(atividade.organizador)
                .font(.subheadline)
            if let url = URL(string: "mailto:\(atividade.email)") {
                Link(atividade.email, destination: url)
                    .font(.subheadline)
            }
            Button {
                dismiss()
            } label: {
                Text("Close")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.arenaGreen)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Color.arenaMint)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .padding(.top, 8)
        }
        .padding(24)
        .presentationDetents([.height(240)])
    }
}

// Visual padrão de toda tela: fundo creme e sem a barra padrão do iOS
extension View {
    func telaArena() -> some View {
        self
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color.arenaCream.ignoresSafeArea())
            .navigationBarBackButtonHidden(true)
            .toolbar(.hidden, for: .navigationBar)
    }
}
