import SwiftUI

// Logo do Arena desenhada com formas (o "play" em faixas + bola de basquete)
struct LogoArena: View {
    var body: some View {
        Canvas { ctx, size in
            // A logo foi desenhada num espaço de 140 x 120; aqui ela se ajusta ao tamanho pedido
            let escala = min(size.width / 140, size.height / 120)
            ctx.scaleBy(x: escala, y: escala)

            // 1. Triângulo inclinado (o "play")
            var triangulo = Path()
            triangulo.move(to: CGPoint(x: 37.5, y: 12))
            triangulo.addLine(to: CGPoint(x: 99.7, y: 58))
            triangulo.addLine(to: CGPoint(x: 17, y: 108))
            triangulo.closeSubpath()

            // 2. O triângulo é pintado só nas faixas, deixando vãos (efeito de velocidade)
            var faixas = ctx
            faixas.clip(to: triangulo)
            let listras: [(Double, Double)] = [(10, 22), (38, 16), (60, 16), (82, 26)]
            for (y, altura) in listras {
                faixas.fill(Path(CGRect(x: 0, y: y, width: 140, height: altura)),
                            with: .color(.arenaGreen))
            }

            // 3. Os dois tracinhos de movimento atrás
            ctx.fill(Path(roundedRect: CGRect(x: 5, y: 40, width: 16, height: 5), cornerRadius: 2.5),
                     with: .color(.arenaGreen))
            ctx.fill(Path(roundedRect: CGRect(x: 0, y: 66, width: 15, height: 5), cornerRadius: 2.5),
                     with: .color(.arenaGreen))

            // 4. A bola laranja
            let c = CGPoint(x: 108, y: 58)
            let r = 20.0
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)),
                     with: .color(.arenaOrange))

            // 5. As linhas da bola de basquete
            var linhas = Path()
            linhas.move(to: CGPoint(x: c.x - r, y: c.y))
            linhas.addLine(to: CGPoint(x: c.x + r, y: c.y))
            linhas.move(to: CGPoint(x: c.x, y: c.y - r))
            linhas.addLine(to: CGPoint(x: c.x, y: c.y + r))
            linhas.move(to: CGPoint(x: c.x - r * 2 / 3, y: c.y - r * 3 / 4))
            linhas.addQuadCurve(to: CGPoint(x: c.x - r * 2 / 3, y: c.y + r * 3 / 4),
                                control: CGPoint(x: c.x - r / 4, y: c.y))
            linhas.move(to: CGPoint(x: c.x + r * 2 / 3, y: c.y - r * 3 / 4))
            linhas.addQuadCurve(to: CGPoint(x: c.x + r * 2 / 3, y: c.y + r * 3 / 4),
                                control: CGPoint(x: c.x + r / 4, y: c.y))

            // Gira as linhas para a bola parecer em movimento
            let giro = CGAffineTransform(translationX: c.x, y: c.y)
                .rotated(by: -25 * .pi / 180)
                .translatedBy(x: -c.x, y: -c.y)
            ctx.stroke(linhas.applying(giro), with: .color(.arenaGreen),
                       style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
        }
        .aspectRatio(140.0 / 120.0, contentMode: .fit)   // mantém a proporção
    }
}

#Preview {
    LogoArena()
        .frame(width: 230)
        .padding()
        .background(Color.arenaCream)
}
