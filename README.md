# Swift Game Project Plan: Orbital Leap

## 1. Title
Orbital Leap

## 2. Elevator Pitch
Um jogo arcade 2D de toque unico onde o jogador controla uma sonda espacial, precisando ter um timing perfeito para saltar da órbita de um planeta para o próximo sem se perder no espaço.

## 3. Core Gameplay Loop
1. A sonda espacial gira automaticamente ao redor do planeta atual.
2. O jogador aguarda o ângulo exato e toca na tela.
3. A sonda viaja em linha reta.
4. **Sucesso:** A sonda atinge a área gravitacional do próximo planeta, ganha 1 ponto, e o ciclo se repete.
5. **Falha:** A sonda erra o planeta e sai da tela, resultando em Game Over.

## 4. Why it's fun
O jogo utiliza uma mecânica "fácil de aprender, difícil de dominar". A tensão aumenta a cada salto bem-sucedido, e a penalidade por errar o timing (perder o jogo) gera um forte apelo de "só mais uma tentativa" (efeito hypercasual).

## 5. Technical Approach (SpriteKit)
- **Gráficos:** Uso de `SKShapeNode` para planetas e jogador (formas geométricas simples, estilo neon/minimalista).
- **Movimento:** Em vez de usar simulação de gravidade complexa, o movimento orbital será feito através de matemática pura: criando um `UIBezierPath` circular e usando `SKAction.follow()` para a sonda percorrer esse caminho de forma previsível.
- **Detecção de Impacto:** `SKPhysicsBody` será usado estritamente no modo "trigger" (sensor) usando `contactTestBitMask`. Não haverá simulação de física de colisão (bouce/friction) para evitar comportamentos erráticos.

## 6. MVP Scope (Minimum Viable Product)
- Apenas dois planetas na tela por vez (o atual e o alvo).
- Quando a sonda acerta o planeta alvo, a câmera sobe, o planeta antigo é deletado e um novo planeta é instanciado.
- Sistema de pontuação básico (High Score salvo usando `UserDefaults`).
- 3 Telas simples (UIKit + SpriteKit): Start Screen, Game HUD (pontuação) e Game Over Screen.

## 7. Biggest Risk + Mitigation
- **Risco:** A matemática para calcular o salto na tangente exata da órbita pode causar bugs onde a sonda não segue a direção que o jogador espera, ou a detecção de colisão falhar se a nave estiver muito rápida.
- **Mitigação:** Usar a propriedade `zRotation` da nave (que já aponta para a frente devido ao parâmetro `orientToPath` da SKAction) para calcular o vetor do salto com trigonometria simples. Além disso, farei a área de colisão (hitbox) do planeta alvo um pouco maior do que o gráfico visual, sendo mais "generoso" com o jogador.

## 8. Future Ideas (Stretch Goals)
*Se o MVP for concluído antes das 6 semanas:*
- Efeitos de partículas (`SKEmitterNode`) deixando um rastro de luz durante o salto.
- Feedback tátil (Haptics) usando `UIImpactFeedbackGenerator` quando a sonda ancorar em um novo planeta.
- Tipos diferentes de planetas (ex: planetas que giram mais rápido ou invertem a direção).
