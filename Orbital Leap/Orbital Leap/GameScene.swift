import SpriteKit
import GameplayKit
import UIKit // Necessário para o Haptic Feedback

struct PhysicsCategory {
    static let nenhuma: UInt32 = 0
    static let sonda: UInt32 = 0x1 << 0
    static let planeta: UInt32 = 0x1 << 1
}

class GameScene: SKScene, SKPhysicsContactDelegate {
    
    // MARK: - Variáveis Principais
    var sonda: SKShapeNode!
    var planetaAtual: SKShapeNode!
    var planetaAlvo: SKShapeNode!
    var camara: SKCameraNode!
    
    // Variáveis para os Stretch Goals
    var rastroParticulas: SKEmitterNode!
    var direcaoHorariaAtual: Bool = false
    var duracaoOrbitaAtual: TimeInterval = 2.0
    
    let raioDaOrbita: CGFloat = 100.0
    let distanciaEntrePlanetas: CGFloat = 350.0
    
    // Pontuação e Estado
    var pontuacao: Int = 0
    var recorde: Int = 0
    var labelPontuacao: SKLabelNode!
    var labelRecorde: SKLabelNode!
    var jogoAtivo = true
    
    // MARK: - Início do Jogo
    override func didMove(to view: SKView) {
        self.backgroundColor = .black
        self.physicsWorld.gravity = .zero
        self.physicsWorld.contactDelegate = self
        
        camara = SKCameraNode()
        self.camera = camara
        addChild(camara)
        
        carregarRecorde()
        configurarHUD()
        inicializarCenario()
    }
    
    // MARK: - Gestão de Dados
    func carregarRecorde() {
        recorde = UserDefaults.standard.integer(forKey: "HighScoreOrbitalLeap")
    }
    
    func guardarRecorde() {
        if pontuacao > recorde {
            recorde = pontuacao
            UserDefaults.standard.set(recorde, forKey: "HighScoreOrbitalLeap")
            labelRecorde.text = "RECORDE: \(recorde)"
        }
    }
    
    // MARK: - Interface (HUD)
    func configurarHUD() {
        let alturaEcra = self.view?.bounds.height ?? 800
        let larguraEcra = self.view?.bounds.width ?? 400
        
        let topoY = (alturaEcra / 2) - 60
        let fundoY = -(alturaEcra / 2) + 60
        let cantoDireitoX = (larguraEcra / 2) - 30
        
        labelPontuacao = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
        labelPontuacao.text = "0"
        labelPontuacao.fontSize = 40
        labelPontuacao.fontColor = .white
        labelPontuacao.zPosition = 100
        labelPontuacao.horizontalAlignmentMode = .right
        labelPontuacao.position = CGPoint(x: cantoDireitoX, y: topoY)
        camara.addChild(labelPontuacao)
        
        labelRecorde = SKLabelNode(fontNamed: "HelveticaNeue-Medium")
        labelRecorde.text = "RECORDE: \(recorde)"
        labelRecorde.fontSize = 20
        labelRecorde.fontColor = .yellow
        labelRecorde.zPosition = 100
        labelRecorde.horizontalAlignmentMode = .center
        labelRecorde.position = CGPoint(x: 0, y: fundoY)
        camara.addChild(labelRecorde)
    }
    
    // MARK: - POSIÇÃO E COR ALEATÓRIAS
    func gerarPosicaoXAleatoria() -> CGFloat {
        let larguraEcra = self.view?.bounds.width ?? 400
        let margemSeguranca: CGFloat = 80
        let limite = (larguraEcra / 2) - margemSeguranca
        return CGFloat.random(in: -limite...limite)
    }
    
    func gerarCorAleatoria() -> UIColor {
        let cores: [UIColor] = [.cyan, .magenta, .green, .orange, .purple, .red, .systemTeal, .systemPink, .systemIndigo]
        return cores.randomElement() ?? .white
    }
    
    // MARK: - Criação de Elementos
    func inicializarCenario() {
        // Resetar as variáveis de órbita para o início padrão
        direcaoHorariaAtual = false
        duracaoOrbitaAtual = 2.0
        
        planetaAtual = criarPlaneta(naPosicao: CGPoint(x: 0, y: -150), cor: .cyan)
        
        let randomX = gerarPosicaoXAleatoria()
        planetaAlvo = criarPlaneta(naPosicao: CGPoint(x: randomX, y: -150 + distanciaEntrePlanetas), cor: gerarCorAleatoria())
        
        criarSonda()
        iniciarOrbita()
        
        camara.position = CGPoint(x: 0, y: planetaAtual.position.y)
    }
    
    func criarPlaneta(naPosicao posicao: CGPoint, cor: UIColor) -> SKShapeNode {
        let planeta = SKShapeNode(circleOfRadius: 40)
        planeta.fillColor = cor
        planeta.strokeColor = .white
        planeta.lineWidth = 2
        planeta.position = posicao
        
        planeta.physicsBody = SKPhysicsBody(circleOfRadius: 45)
        planeta.physicsBody?.isDynamic = false
        planeta.physicsBody?.categoryBitMask = PhysicsCategory.planeta
        planeta.physicsBody?.contactTestBitMask = PhysicsCategory.sonda
        planeta.physicsBody?.collisionBitMask = PhysicsCategory.nenhuma
        
        addChild(planeta)
        return planeta
    }
    
    func criarSonda() {
        sonda = SKShapeNode(circleOfRadius: 10)
        sonda.fillColor = .yellow
        sonda.strokeColor = .white
        sonda.lineWidth = 2
        sonda.zPosition = 10
        
        sonda.position = CGPoint(x: planetaAtual.position.x, y: planetaAtual.position.y + raioDaOrbita)
        
        sonda.physicsBody = SKPhysicsBody(circleOfRadius: 10)
        sonda.physicsBody?.isDynamic = true
        sonda.physicsBody?.affectedByGravity = false
        sonda.physicsBody?.categoryBitMask = PhysicsCategory.sonda
        sonda.physicsBody?.contactTestBitMask = PhysicsCategory.planeta
        sonda.physicsBody?.collisionBitMask = PhysicsCategory.nenhuma
        
        addChild(sonda)
        
        // Configurar Efeitos de Partículas Programaticamente
        rastroParticulas = SKEmitterNode()
        rastroParticulas.particleLifetime = 0.5
        rastroParticulas.particleBlendMode = .add
        rastroParticulas.particleBirthRate = 0 // Inicia desligado
        rastroParticulas.particleSize = CGSize(width: 8, height: 8)
        rastroParticulas.particleColor = .yellow
        rastroParticulas.particleAlpha = 0.8
        rastroParticulas.particleAlphaSpeed = -1.5
        rastroParticulas.particleScale = 1.0
        rastroParticulas.particleScaleSpeed = -2.0
        rastroParticulas.emissionAngleRange = .pi / 4
        
        // Define que as partículas ficam na cena geral, criando um rastro
        rastroParticulas.targetNode = self
        sonda.addChild(rastroParticulas)
    }
    
    // MARK: - Movimento
    func iniciarOrbita() {
        let anguloInicial = CGFloat.pi / 2
        let anguloFinal = direcaoHorariaAtual ? (anguloInicial - CGFloat.pi * 2) : (anguloInicial + CGFloat.pi * 2)
        
        let caminhoCircular = UIBezierPath(arcCenter: planetaAtual.position,
                                           radius: raioDaOrbita,
                                           startAngle: anguloInicial,
                                           endAngle: anguloFinal,
                                           clockwise: !direcaoHorariaAtual)
        
        let acaoOrbitar = SKAction.follow(caminhoCircular.cgPath,
                                          asOffset: false,
                                          orientToPath: true,
                                          duration: duracaoOrbitaAtual)
        
        sonda.run(SKAction.repeatForever(acaoOrbitar), withKey: "acaoOrbita")
    }
    
    // MARK: - Interação (Toque)
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if jogoAtivo {
            if sonda.action(forKey: "acaoOrbita") != nil {
                sonda.removeAction(forKey: "acaoOrbita")
                
                // Liga as partículas de rastro durante o salto
                rastroParticulas.particleBirthRate = 200
                
                var angulo = sonda.zRotation
                
                // CORREÇÃO: Compensa o ângulo invertendo-o 180 graus quando a órbita é horária
                if direcaoHorariaAtual {
                    angulo += CGFloat.pi
                }
                
                let distancia: CGFloat = 1500.0
                let dx = cos(angulo) * distancia
                let dy = sin(angulo) * distancia
                
                let acaoSalto = SKAction.moveBy(x: dx, y: dy, duration: 1.5)
                sonda.run(acaoSalto, withKey: "acaoSalto")
            }
        } else {
            if let view = self.view {
                let novaCena = GameScene(size: view.bounds.size)
                novaCena.scaleMode = .resizeFill
                view.presentScene(novaCena)
            }
        }
    }
    
    // MARK: - Game Loop
    override func update(_ currentTime: TimeInterval) {
        guard jogoAtivo else { return }
        
        if sonda.action(forKey: "acaoSalto") != nil {
            let diferençaY = sonda.position.y - camara.position.y
            let diferençaX = abs(sonda.position.x - camara.position.x)
            
            if diferençaY > 500 || diferençaX > 400 {
                ativarGameOver()
            }
        }
    }
    
    // MARK: - Fim do Jogo
    func ativarGameOver() {
        jogoAtivo = false
        sonda.removeAllActions()
        rastroParticulas.particleBirthRate = 0 // Desliga as partículas ao perder
        guardarRecorde()
        
        // Haptic de erro ao perder
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        
        let labelGameOver = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
        labelGameOver.text = "GAME OVER"
        labelGameOver.fontSize = 50
        labelGameOver.fontColor = .red
        labelGameOver.position = CGPoint(x: 0, y: 0)
        labelGameOver.zPosition = 100
        camara.addChild(labelGameOver)
        
        let labelRestart = SKLabelNode(fontNamed: "HelveticaNeue-Medium")
        labelRestart.text = "Toca para recomeçar"
        labelRestart.fontSize = 20
        labelRestart.fontColor = .white
        labelRestart.position = CGPoint(x: 0, y: -50)
        labelRestart.zPosition = 100
        camara.addChild(labelRestart)
    }
    
    // MARK: - Colisões
    func didBegin(_ contact: SKPhysicsContact) {
        guard jogoAtivo else { return }
        
        let corpoA = contact.bodyA
        let corpoB = contact.bodyB
        
        if (corpoA.categoryBitMask == PhysicsCategory.sonda && corpoB.node == planetaAlvo) ||
           (corpoB.categoryBitMask == PhysicsCategory.sonda && corpoA.node == planetaAlvo) {
            capturarNovoPlaneta()
        }
    }
    
    func capturarNovoPlaneta() {
        sonda.removeAction(forKey: "acaoSalto")
        
        // Desliga as partículas ao ancorar no planeta
        rastroParticulas.particleBirthRate = 0
        
        // Adiciona o feedback tátil (vibração média)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        
        let planetaAntigo = planetaAtual
        planetaAntigo?.removeFromParent()
        planetaAtual = planetaAlvo
        
        pontuacao += 1
        labelPontuacao.text = "\(pontuacao)"
        
        // Gera novos parâmetros de órbita (Aleatoriza direção e velocidade)
        direcaoHorariaAtual = Bool.random()
        duracaoOrbitaAtual = TimeInterval.random(in: 1.0...2.5) // Planetas podem girar mais rápido ou mais devagar
        
        let novaPosicaoY = planetaAtual.position.y + distanciaEntrePlanetas
        let randomX = gerarPosicaoXAleatoria()
        planetaAlvo = criarPlaneta(naPosicao: CGPoint(x: randomX, y: novaPosicaoY), cor: gerarCorAleatoria())
        
        iniciarOrbita()
        
        let acaoCamara = SKAction.move(to: CGPoint(x: 0, y: planetaAtual.position.y), duration: 0.4)
        camara.run(acaoCamara)
    }
}
