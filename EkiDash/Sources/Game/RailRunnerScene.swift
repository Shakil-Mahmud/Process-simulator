import SpriteKit

private enum PhysicsCategory {
    static let player: UInt32 = 0x1 << 0
    static let obstacle: UInt32 = 0x1 << 1
    static let coin: UInt32 = 0x1 << 2
    static let ground: UInt32 = 0x1 << 3
}

/// An endless runner whose pace is driven by the real train's GPS speed.
/// Faster physical travel scrolls the world faster and spawns obstacles
/// more often; as the train brakes into a stop, a "Perfect Stop" challenge
/// arms itself and rewards a well-timed tap.
final class RailRunnerScene: SKScene, SKPhysicsContactDelegate {

    /// Supplies the current real-world speed in km/h every frame.
    var speedProvider: (() -> Double) = { 0 }
    var onScoreChange: ((Int) -> Void)?
    var onPerfectStop: (() -> Void)?

    private var player: SKShapeNode!
    private var groundY: CGFloat = 0
    private var isOnGround = true

    private var score = 0 {
        didSet { onScoreChange?(score) }
    }
    private var lastUpdateTime: TimeInterval = 0
    private var timeSinceLastObstacle: TimeInterval = 0
    private var timeSinceLastCoin: TimeInterval = 0

    // Perfect Stop challenge state
    private var speedHistoryKmh: [Double] = []
    private var stopChallengeArmed = false
    private var stopChallengeDeadline: TimeInterval = 0
    private var stopPromptLabel: SKLabelNode!

    private var scoreLabel: SKLabelNode!

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.09, green: 0.11, blue: 0.18, alpha: 1)
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.2)
        physicsWorld.contactDelegate = self

        groundY = size.height * 0.22
        setUpGround()
        setUpPlayer()
        setUpHUD()
    }

    private func setUpGround() {
        let ground = SKNode()
        ground.position = CGPoint(x: 0, y: groundY)
        ground.physicsBody = SKPhysicsBody(edgeFrom: CGPoint(x: -size.width, y: 0), to: CGPoint(x: size.width * 4, y: 0))
        ground.physicsBody?.categoryBitMask = PhysicsCategory.ground
        ground.physicsBody?.friction = 0
        addChild(ground)

        let rail = SKSpriteNode(color: SKColor(white: 1, alpha: 0.25), size: CGSize(width: size.width, height: 3))
        rail.position = CGPoint(x: size.width / 2, y: groundY)
        rail.zPosition = 1
        addChild(rail)
    }

    private func setUpPlayer() {
        player = SKShapeNode(rectOf: CGSize(width: 34, height: 34), cornerRadius: 8)
        player.fillColor = SKColor(red: 1.0, green: 0.55, blue: 0.2, alpha: 1)
        player.strokeColor = .clear
        player.position = CGPoint(x: size.width * 0.22, y: groundY + 17)
        player.zPosition = 10
        player.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 30, height: 30))
        player.physicsBody?.categoryBitMask = PhysicsCategory.player
        player.physicsBody?.contactTestBitMask = PhysicsCategory.obstacle | PhysicsCategory.coin
        player.physicsBody?.collisionBitMask = PhysicsCategory.ground
        player.physicsBody?.allowsRotation = false
        player.physicsBody?.restitution = 0
        addChild(player)
    }

    private func setUpHUD() {
        scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        scoreLabel.fontSize = 20
        scoreLabel.fontColor = .white
        scoreLabel.horizontalAlignmentMode = .left
        scoreLabel.position = CGPoint(x: 16, y: size.height - 40)
        scoreLabel.zPosition = 20
        scoreLabel.text = "0 pts"
        addChild(scoreLabel)

        stopPromptLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        stopPromptLabel.fontSize = 28
        stopPromptLabel.fontColor = SKColor(red: 0.3, green: 1, blue: 0.5, alpha: 1)
        stopPromptLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.65)
        stopPromptLabel.zPosition = 30
        stopPromptLabel.text = "TAP! PERFECT STOP"
        stopPromptLabel.isHidden = true
        addChild(stopPromptLabel)
    }

    // MARK: Input

    func handleTap() {
        if stopChallengeArmed {
            resolveStopChallenge(success: true)
            return
        }
        guard isOnGround else { return }
        isOnGround = false
        player.physicsBody?.applyImpulse(CGVector(dx: 0, dy: 320))
    }

    // MARK: Frame loop

    override func update(_ currentTime: TimeInterval) {
        let dt = lastUpdateTime == 0 ? 0 : min(currentTime - lastUpdateTime, 1.0 / 20.0)
        lastUpdateTime = currentTime

        let speedKmh = speedProvider()
        trackSpeedForStopChallenge(speedKmh: speedKmh, now: currentTime)

        let scrollSpeed = GameConfig.scrollSpeed(forKmh: speedKmh)
        scrollWorld(by: scrollSpeed * CGFloat(dt))

        timeSinceLastObstacle += dt
        let obstacleInterval = GameConfig.obstacleInterval(forKmh: speedKmh)
        if timeSinceLastObstacle >= obstacleInterval && !stopChallengeArmed {
            timeSinceLastObstacle = 0
            spawnObstacle()
        }

        timeSinceLastCoin += dt
        if timeSinceLastCoin >= GameConfig.coinInterval {
            timeSinceLastCoin = 0
            spawnCoin()
        }

        if dt > 0 {
            score += Int(Double(GameConfig.survivalScorePerSecond) * dt)
        }

        if !isOnGround, player.position.y <= groundY + 17, (player.physicsBody?.velocity.dy ?? 0) <= 0 {
            isOnGround = true
            player.position.y = groundY + 17
            player.physicsBody?.velocity = .zero
        }

        if stopChallengeArmed && currentTime >= stopChallengeDeadline {
            resolveStopChallenge(success: false)
        }

        scoreLabel.text = "\(score) pts"
    }

    private func scrollWorld(by dx: CGFloat) {
        enumerateChildNodes(withName: "scrolling") { node, _ in
            node.position.x -= dx
            if node.position.x < -60 {
                node.removeFromParent()
            }
        }
    }

    // MARK: Spawning

    private func spawnObstacle() {
        let obstacle = SKSpriteNode(color: SKColor(red: 0.85, green: 0.25, blue: 0.3, alpha: 1), size: CGSize(width: 22, height: 40))
        obstacle.name = "scrolling"
        obstacle.position = CGPoint(x: size.width + 40, y: groundY + 20)
        obstacle.zPosition = 5
        obstacle.physicsBody = SKPhysicsBody(rectangleOf: obstacle.size)
        obstacle.physicsBody?.isDynamic = false
        obstacle.physicsBody?.categoryBitMask = PhysicsCategory.obstacle
        obstacle.physicsBody?.contactTestBitMask = PhysicsCategory.player
        obstacle.physicsBody?.collisionBitMask = 0
        addChild(obstacle)
    }

    private func spawnCoin() {
        let coin = SKShapeNode(circleOfRadius: 9)
        coin.name = "scrolling"
        coin.fillColor = SKColor(red: 1, green: 0.85, blue: 0.2, alpha: 1)
        coin.strokeColor = .clear
        let heightJitter = CGFloat.random(in: 0...60)
        coin.position = CGPoint(x: size.width + 40, y: groundY + 20 + heightJitter)
        coin.zPosition = 5
        coin.physicsBody = SKPhysicsBody(circleOfRadius: 9)
        coin.physicsBody?.isDynamic = false
        coin.physicsBody?.categoryBitMask = PhysicsCategory.coin
        coin.physicsBody?.contactTestBitMask = PhysicsCategory.player
        coin.physicsBody?.collisionBitMask = 0
        addChild(coin)
    }

    // MARK: Perfect Stop challenge

    private func trackSpeedForStopChallenge(speedKmh: Double, now: TimeInterval) {
        speedHistoryKmh.append(speedKmh)
        if speedHistoryKmh.count > 20 { speedHistoryKmh.removeFirst() }
        guard !stopChallengeArmed else { return }

        let wasRolling = speedHistoryKmh.dropLast().contains { $0 >= GameConfig.brakingArmSpeedKmh }
        if wasRolling && speedKmh <= GameConfig.stopThresholdKmh {
            armStopChallenge(now: now)
        }
    }

    private func armStopChallenge(now: TimeInterval) {
        stopChallengeArmed = true
        stopChallengeDeadline = now + GameConfig.stopChallengeWindow
        stopPromptLabel.isHidden = false
        stopPromptLabel.setScale(0.6)
        stopPromptLabel.run(.scale(to: 1.0, duration: 0.15))
    }

    private func resolveStopChallenge(success: Bool) {
        stopChallengeArmed = false
        stopPromptLabel.isHidden = true
        speedHistoryKmh.removeAll()
        if success {
            score += GameConfig.perfectStopBonus
            onPerfectStop?()
            flashBackground(SKColor(red: 0.15, green: 0.6, blue: 0.3, alpha: 1))
        }
    }

    private func flashBackground(_ color: SKColor) {
        let original = backgroundColor
        run(.sequence([
            .run { [weak self] in self?.backgroundColor = color },
            .wait(forDuration: 0.15),
            .run { [weak self] in self?.backgroundColor = original },
        ]))
    }

    // MARK: Contacts

    func didBegin(_ contact: SKPhysicsContact) {
        let categories = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask
        if categories == PhysicsCategory.player | PhysicsCategory.obstacle {
            score = max(0, score - GameConfig.obstaclePenalty)
            [contact.bodyA.node, contact.bodyB.node].forEach {
                if $0?.physicsBody?.categoryBitMask == PhysicsCategory.obstacle {
                    $0?.removeFromParent()
                }
            }
            flashBackground(SKColor(red: 0.6, green: 0.15, blue: 0.15, alpha: 1))
        } else if categories == PhysicsCategory.player | PhysicsCategory.coin {
            score += GameConfig.coinScore
            [contact.bodyA.node, contact.bodyB.node].forEach {
                if $0?.physicsBody?.categoryBitMask == PhysicsCategory.coin {
                    $0?.removeFromParent()
                }
            }
        }
    }
}
