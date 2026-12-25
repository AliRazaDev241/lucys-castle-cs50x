-- showcase with colliders drawn
-- showcase with death and loss
-- showcase with win

function love.load()
    love.window.setTitle("Lucys Castle ")
    love.mouse.setVisible(false)


    

    camera = require"libraries/camera"
    cam = camera()
    wf = require"libraries/windfield"
    world = wf.newWorld(0, 10000)

    local screenWidth, screenHeight = love.window.getDesktopDimensions()
    love.window.setMode(screenWidth, screenHeight, {fullscreen = true, resizable = true})
    

    sti = require"libraries/sti"
    anim8 = require"libraries/anim8"
    love.graphics.setDefaultFilter("nearest", "nearest")
    gameMap = sti("maps/map.lua")
    


    state = {
        menu = true, 
        running = false,
        paused = false,
        ended = true 
    }
    local button = {
        menu_state = {}
    }
    world:addCollisionClass("enemy")
    world:addCollisionClass("attack", {ignores = {"enemy"}})
    world:addCollisionClass("player", {ignores = {"enemy", "attack"}})
    

    player = {}
    hitbox = {}
    player.collider = world:newBSGRectangleCollider(360, 250, 60, 100, 10)
    player.collider:setFixedRotation(true)
    player.collider:setType("dynamic")
    player.x = 100
    player.y = 250
    player.w = 60
    player.h = 100
    player.speed= 200
    player.jumpHeight = -500
    player.maxHealth = 5
    player.currentHealth = player.maxHealth
    player.invulnerabilityFrames = 5
    player.isDead = false
    player.deathAnimationPlayed = false

    maxJumps = 1
    jumpCount= 0 
    jumpTimer = 0
    jumpDelay = 0.7
    isDashing = false
    maxDashes = 1
    dashCount = 0
    dashTimer = 0
    dashDelay = 1
    dashDistance = 200
    damagedTimer = 0
    damaged = false

    attackDamage = 1
    comboCounter = 0
    comboTimer = 2
    attackTimer = 0
    attackDelay = 0.35
    isAttacking = false
    
    

    enemies= {
        demon = {
            health = 3,
            currentHealth = 3,
            animations= {}
            }
    }
    enemies.demon.animations.spritesheet = love.graphics.newImage("sprites/demon/demon_slime_FREE_v1.0_288x160_spritesheet.png")
    enemies.demon.animations.grid = anim8.newGrid(288, 160, enemies.demon.animations.spritesheet:getWidth(), enemies.demon.animations.spritesheet:getHeight())
    enemies.demon.animations.idle = anim8.newAnimation(enemies.demon.animations.grid("1-6", 1), 0.2)
    enemies.demon.animations.walk = anim8.newAnimation(enemies.demon.animations.grid("1-12", 2), 0.08)
    enemies.demon.animations.attack = anim8.newAnimation(enemies.demon.animations.grid("1-15", 3), 0.08)
    enemies.demon.animations.hit = anim8.newAnimation(enemies.demon.animations.grid("1-5", 4), 0.08)
    enemies.demon.animations.dead = anim8.newAnimation(enemies.demon.animations.grid("1-22", 5), 0.1)

    demon = enemies.demon
    demon.anim = enemies.demon.animations.idle
    demon.spritesheet = enemies.demon.animations.spritesheet

    demon.x = 1100
    demon.y = 870
    demon.w = 150
    demon.h = 200
    demon.collider = world:newBSGRectangleCollider(demon.x, demon.y, demon.w, demon.h, 10)
    demon.isDead = false
    demon.deathAnimationPlayed = false
    demon_damaged = false
    demon_damagedTimer = 0 
    demon.invulnerabilityFrames = 2
    demon.hitAnimationDuration = 1
    demon.isHit = false
    demon.hitAnimationTimer = 0
    

    demon.collider:setFixedRotation(true)
    demon.collider:setType("kinematic")
    player.collider:setCollisionClass("player")
    demon.collider:setCollisionClass("enemy")
   
   
    player.right_spriteSheet = love.graphics.newImage("sprites/player/_Right.png")
    player.turn_spriteSheet = love.graphics.newImage("sprites/player/_RightTurn.png")
    player.idle_right_spriteSheet = love.graphics.newImage("sprites/player/_Idle_Right.png")
    player.jump_spriteSheet = love.graphics.newImage("sprites/player/_Jump.png")
    player.fall_spriteSheet = love.graphics.newImage("sprites/player/_Fall.png")
    player.dash_spriteSheet = love.graphics.newImage("sprites/player/_Roll.png")
    player.dash2_spriteSheet = love.graphics.newImage("sprites/player/_Dash.png")
    player.attack1_spriteSheet = love.graphics.newImage("sprites/player/_Attack.png")
    player.still_attack1_spriteSheet = love.graphics.newImage("sprites/player/_AttackNoMovement.png")
    player.attack2_spriteSheet = love.graphics.newImage("sprites/player/_Attack2.png")
    player.still_attack2_spriteSheet = love.graphics.newImage("sprites/player/_Attack2NoMovement.png")
    player.combo_spriteSheet = love.graphics.newImage("sprites/player/_AttackCombo.png")
    player.still_combo_spriteSheet = love.graphics.newImage("sprites/player/_AttackComboNoMovement.png")
    player.heartFull = love.graphics.newImage("sprites/player/heart.png")
    player.heartEmpty = love.graphics.newImage("sprites/player/heart-empty.png")
    player.headUI = love.graphics.newImage("sprites/player/nyx8.png")
    player.hit_spriteSheet = love.graphics.newImage("sprites/player/_Hit.png")
    player.death_spriteSheet = love.graphics.newImage("sprites/player/_Death.png")
    player.moving_death_spriteSheet = love.graphics.newImage("sprites/player/_DeathNoMovement.png")

    player.right_grid = anim8.newGrid(120, 80, player.right_spriteSheet:getWidth(), player.right_spriteSheet:getHeight())
    player.idle_right_grid = anim8.newGrid(120, 80, player.idle_right_spriteSheet:getWidth(), player.idle_right_spriteSheet:getHeight())
    player.jump_grid = anim8.newGrid(120, 80, player.jump_spriteSheet:getWidth(), player.jump_spriteSheet:getHeight())
    player.fall_grid = anim8.newGrid(120, 80, player.fall_spriteSheet:getWidth(), player.fall_spriteSheet:getHeight())
    player.dash_grid = anim8.newGrid(120, 80, player.dash_spriteSheet:getWidth(), player.dash_spriteSheet:getHeight())
    player.dash2_grid = anim8.newGrid(120, 80, player.dash2_spriteSheet:getWidth(), player.dash2_spriteSheet:getHeight())
    player.attack1_grid = anim8.newGrid(120, 80, player.attack1_spriteSheet:getWidth(), player.attack1_spriteSheet:getHeight())
    player.still_attack1_grid = anim8.newGrid(120, 80, player.still_attack1_spriteSheet:getWidth(), player.still_attack1_spriteSheet:getHeight())
    player.attack2_grid = anim8.newGrid(120, 80, player.attack2_spriteSheet:getWidth(), player.attack2_spriteSheet:getHeight())
    player.still_attack2_grid = anim8.newGrid(120, 80, player.still_attack2_spriteSheet:getWidth(), player.still_attack2_spriteSheet:getHeight())
    player.combo_grid = anim8.newGrid(120, 80, player.combo_spriteSheet:getWidth(), player.combo_spriteSheet:getHeight())
    player.still_combo_grid = anim8.newGrid(120, 80, player.still_combo_spriteSheet:getWidth(), player.still_combo_spriteSheet:getHeight())
    player.hit_grid = anim8.newGrid(120, 80, player.hit_spriteSheet:getWidth(), player.hit_spriteSheet:getHeight())
    player.death_grid = anim8.newGrid(120, 80, player.death_spriteSheet:getWidth(), player.death_spriteSheet:getHeight())
    player.moving_death_grid = anim8.newGrid(120, 80, player.moving_death_spriteSheet:getWidth(), player.moving_death_spriteSheet:getHeight())

    player.animations = {}
    player.animations.right = anim8.newAnimation( player.right_grid("1-10", 1), 0.08) 
    player.animations.idle_right = anim8.newAnimation(player.idle_right_grid("1-10", 1), 0.15)
    player.animations.jump = anim8.newAnimation(player.jump_grid("1-3", 1), 0.5)
    player.animations.fall = anim8.newAnimation(player.fall_grid("1-3", 1), 0.5)
    player.animations.dash2 = anim8.newAnimation(player.dash2_grid("1-2", 1), 0.05)
    player.animations.attack1 = anim8.newAnimation(player.attack1_grid("1-4", 1), 0.05)
    player.animations.attack2 = anim8.newAnimation(player.attack2_grid("1-6", 1), 0.05)
    player.animations.combo = anim8.newAnimation(player.combo_grid("1-10", 1), 0.05)
    player.animations.still_attack1 = anim8.newAnimation(player.still_attack1_grid("1-4", 1), 0.05)
    player.animations.still_attack2 = anim8.newAnimation(player.still_attack2_grid("1-6", 1), 0.05)
    player.animations.still_combo = anim8.newAnimation(player.still_combo_grid("1-10", 1), 0.05)
    player.animations.hit = anim8.newAnimation(player.hit_grid("1-1", 1), 0.1)
    player.animations.death = anim8.newAnimation(player.death_grid("1-10", 1), 0.09)
    player.animations.moving_death = anim8.newAnimation(player.moving_death_grid("1-10", 1), 0.09)

    player.anim = player.animations.idle_right
    player.spritesheet = player.idle_right_spriteSheet
    
    background = love.graphics.newImage("sprites/background.jpg")
    background:setFilter("nearest", "nearest")
    
    local windowWidth, windowHeight = love.graphics.getDimensions()
    local bgWidth, bgHeight = background:getWidth(), background:getHeight()
    
    bgScaleX = windowWidth / bgWidth
    bgScaleY = windowHeight / bgHeight


    sounds = {}
    sounds.music = love.audio.newSource("sounds/bossMusic.mp3", "stream")
    sounds.playerWalk = love.audio.newSource("sounds/playerWalk.mp3", "static")
    sounds.playerDash = love.audio.newSource("sounds/playerDash.mp3", "static")
    sounds.playerHurt = love.audio.newSource("sounds/playerHurt.mp3", "static")
    sounds.playerAttack = love.audio.newSource("sounds/playerAttack.mp3", "static")
    sounds.demonDeath = love.audio.newSource("sounds/DemonDeath.mp3", "static")
    sounds.playerDeath = love.audio.newSource("sounds/playerDeath.mp3", "static")
    sounds.demonHurt = love.audio.newSource("sounds/demonHurt.mp3", "static")
    sounds.demonWalk = love.audio.newSource("sounds/demonWalk.mp3", "static")
    sounds.demonWin = love.audio.newSource("sounds/demonWin.mp3", "static")
    
    sounds.music:play()
    sounds.music:setLooping(true)
    
    sounds.music:setVolume(0.35)        
    sounds.playerWalk:setVolume(0.7)   
    sounds.playerDash:setVolume(1)   
    sounds.playerHurt:setVolume(0.8)   
    sounds.playerAttack:setVolume(0.5)
    sounds.demonDeath:setVolume(0.8)
    sounds.playerDeath:setVolume(0.5)
    sounds.demonHurt:setVolume(0.3)
    sounds.demonWalk:setVolume(0.05)
    sounds.demonWalk:setPitch(2.5)

    local xPressedPrevFrame = false

    local ground= world:newRectangleCollider(-1000, 1070, 10000, 100)
    ground:setType("static")

    local left_wall = world:newRectangleCollider(-100, 70, 100, 1000)
    left_wall:setType("static")
    local right_wall = world:newRectangleCollider(1580, 70, 100, 1000)
    right_wall:setType("static")
   

end

function love.update(dt)
    if player.collider then
        if py == 0 then
            isJumping = false
        end
        if love.keyboard.isDown("right") then 
            movingRight = true
        elseif love.keyboard.isDown("left") then
            movingRight = false
        end
        
            
        local px, py = player.collider:getLinearVelocity()
        if love.keyboard.isDown("right") and love.keyboard.isDown("left") then
            --do nothing
        elseif love.keyboard.isDown("right") and px < 300 and not damaged and not isDashing and not isAttacking and love.timer.getTime() - attackTimer >= 0.1 and love.timer.getTime() - damagedTimer >= 0.5 then
            player.collider:setLinearVelocity(800,0)
            isMoving = true
            sounds.playerWalk:play()
        elseif love.keyboard.isDown("left") and px > -300 and not damaged and not isDashing and not isAttacking and love.timer.getTime() - attackTimer >= 0.1 and love.timer.getTime() - damagedTimer >= 0.5 then
            player.collider:setLinearVelocity(-800,0)
            isMoving = true
            sounds.playerWalk:play()
        else
            isMoving = false
        end
        if love.keyboard.isDown("z") and py > -8000 and  not damaged and not isJumping and jumpCount < maxJumps and py == 0 and not isDashing and not isAttacking and love.timer.getTime() - jumpTimer >= 0.1  then
            if love.timer.getTime() - jumpTimer >= jumpDelay then
                player.collider :applyLinearImpulse(0,-28000)
                isJumping = true
                jumpCount = jumpCount + 1 
                jumpTimer = love.timer.getTime()
            end
        end

        if px == 0 then
            sounds.playerWalk:stop()
        end
        
        if  py == 0 and love.timer.getTime() - jumpTimer >= jumpDelay then
            jumpCount = 0
        end


        if movingRight == true then
            Xoffset = 50
        else
            Xoffset = -160
        end
        hitbox.x = player.x + Xoffset
        hitbox.y = player.y - 50
        hitbox.w = 120
        hitbox.h = 80   
        if love.keyboard.isDown("x")  and not xPressedPrevFrame and not damaged and  not isAttacking then
            if love.timer.getTime() - attackTimer >= attackDelay then
                player.attack_hitbox = world:newRectangleCollider(hitbox.x, hitbox.y, hitbox.w, hitbox.h)
                player.attack_hitbox:setType("static")
                player.attack_hitbox:setFixedRotation(true)
                player.attack_hitbox:setCollisionClass("attack")
                xPressedPrevFrame = true
                isAttacking = true
                comboCounter = comboCounter + 1
                attackTimer = love.timer.getTime()
                sounds.playerAttack:play()
            end
        end
        if not love.keyboard.isDown("x") and xPressedPrevFrame and not damaged then
            if player.attack_hitbox then
                player.attack_hitbox:destroy()
                player.attack_hitbox = nil
            end
            xPressedPrevFrame = false
        end
        

        if love.keyboard.isDown("c") and not damaged and not isDashing and dashCount < maxDashes and not isAttacking then
            if love.timer.getTime() - dashTimer >= dashDelay then
                isDashing = true
                dashCount = dashCount + 1 
                dashTimer = love.timer.getTime()
                player.collider:setGravityScale(0)
                sounds.playerDash:play()
        
                if movingRight then
                    player.collider:setLinearVelocity(1200,0)
                else
                    player.collider:setLinearVelocity(-1200,0)
                    
                end
            else
                sounds.playerDash:stop()
            end
        elseif py < -100 then
            player.anim = player.animations.jump
            player.spritesheet = player.jump_spriteSheet
            attackTimer = love.timer.getTime()
            isJumping = true
        elseif py > 50 then
            player.anim = player.animations.fall
            player.spritesheet = player.fall_spriteSheet
            isJumping = false
        elseif px > 0 then
            player.anim = player.animations.right
            player.spritesheet = player.right_spriteSheet
            movingRight = true
        elseif px < 0 then
            player.anim = player.animations.right
            player.spritesheet = player.right_spriteSheet
            movingRight = false
        else
            player.anim = player.animations.idle_right
            player.spritesheet = player.idle_right_spriteSheet
        end
        
        if isAttacking and comboCounter == 0 and not isMoving then
            player.anim = player.animations.still_attack1
            player.spritesheet = player.still_attack1_spriteSheet
        elseif isAttacking and comboCounter == 0  then
            player.anim = player.animations.attack1
            player.spritesheet = player.attack1_spriteSheet
        elseif isAttacking and comboCounter == 1 and not isMoving then
            player.anim = player.animations.still_attack2
            player.spritesheet = player.still_attack2_spriteSheet
        elseif isAttacking and comboCounter == 1 then
            player.anim = player.animations.attack2
            player.spritesheet = player.attack2_spriteSheet
        
        elseif isAttacking and comboCounter > 1 and not isMoving then
            player.anim = player.animations.still_combo
            player.spritesheet = player.still_combo_spriteSheet 
        elseif isAttacking and comboCounter > 1 then
            player.anim = player.animations.combo
            player.spritesheet = player.combo_spriteSheet    
        end
        if isDashing then
            player.anim = player.animations.dash2
            player.spritesheet = player.dash2_spriteSheet
        end
        if  love.timer.getTime() - attackTimer > comboTimer then
            comboCounter = 0
        end
        if  love.timer.getTime() - attackTimer >= attackDelay then
            isAttacking = false
        end



        if  love.timer.getTime() - dashTimer >= 0.2 then
            player.collider:setGravityScale(1)
            isDashing = false
        end
        if  love.timer.getTime() - dashTimer >= dashDelay then
            player.collider:setGravityScale(1)
            dashCount = 0
        end
        
        if demon.collider then
            if checkCollision(demon, player) and love.timer.getTime() - damagedTimer >= 2 then
                damagedTimer = love.timer.getTime()
                if  love.timer.getTime() - damagedTimer < player.invulnerabilityFrames and not damaged then
                    player.currentHealth = player.currentHealth - 1
                    damaged = true
                    player.anim = player.animations.hit
                    player.spritesheet = player.hit_spriteSheet
                    if player.currentHealth ~= 0 then
                        sounds.playerHurt:play()
                    end
                    if movingRight then
                        player.collider:applyLinearImpulse(-15000,0)
                    else
                        player.collider:applyLinearImpulse(10000,0)
                    end
                end
            else
                damaged = false
            end

            local directionX = player.x - demon.x
            local demonSpeed = 100 
    
            if not demon.isDead then
                if math.abs(directionX) > 1 and not demon_damaged then
                    demon.x = demon.x + (directionX / math.abs(directionX)) * demonSpeed * dt
                    demon.collider:setX(demon.x)
                end
            end
            
            if math.abs(directionX) > 1 and not demon_damaged and player.currentHealth ~= 0 and not demon.isHit then
                demon.anim = demon.animations.walk
                sounds.demonWalk:play()
            elseif demon.currentHealth ~= 0 then
                demon.anim = demon.animations.idle
                sounds.demonWalk:stop()
            end

           

            if demon.isHit then
                demon.hitAnimationTimer = demon.hitAnimationTimer + dt
                if demon.hitAnimationTimer >= demon.hitAnimationDuration then
                    demon.isHit = false
                    demon.hitAnimationTimer = 0
                    demon.anim = demon.animations.idle
                end
            end
        
            if checkCollision(demon, hitbox) and love.timer.getTime() - demon_damagedTimer >= 0.6 and love.keyboard.isDown("x") then
                demon_damagedTimer = love.timer.getTime()
                if love.timer.getTime() - damagedTimer < demon.invulnerabilityFrames and not demon_damaged then
                    demon.currentHealth = demon.currentHealth - 1
                    demon_damaged = true
                    demon.isHit = true
                    demon.anim = demon.animations.hit
                    sounds.demonHurt:play()
                end
            end
            if love.timer.getTime() - demon_damagedTimer >= 0.6 then
                demon_damaged = false
            end
            


            if demon.currentHealth == 0 then
                demon.anim = demon.animations.dead
                demon.collider:destroy()
                demon.collider = nil
                demon.isDead= true
                demon.deathAnimationPlayed = false
                sounds.music:stop()
                sounds.demonDeath:play()
            end

        end

        
        if demon.isDead then
            if not demon.deathAnimationPlayed then
                if demon.anim.position == #demon.anim.frames then
                    demon.deathAnimationPlayed = true
                end
            end
        end
        
        
        
        
    end

    if player.currentHealth == 0 and player.collider and not player.collider:isDestroyed() then
        player.collider:destroy()
        player.collider = nil
        player.isDead = true
        player.deathAnimationPlayed = false
        sounds.music:stop()
        sounds.demonWalk:stop()
        sounds.playerDeath:play()
        sounds.demonWin:play()
        if isMoving then
            player.spritesheet = player.death_spriteSheet
            player.anim = player.animations.death
        else
            player.spritesheet = player.moving_death_spriteSheet
            player.anim = player.animations.moving_death
        end
    end

    

    if player.isDead then
        if not player.deathAnimationPlayed then 
            if player.anim.position == #player.anim.frames then
                player.deathAnimationPlayed = true
            end
        end
    end
    if not player.isDead or not player.deathAnimationPlayed then
        player.anim:update(dt)
    end


    xPressedPrevFrame = love.keyboard.isDown("x")
    
    
    

    world:update(dt)
    if player.collider then
        player.x = player.collider:getX()
        player.y = player.collider:getY()
    end

    cam:lookAt(player.x, player.y )

    demon.anim:update(dt)


end

function love.draw(draw)
    love.graphics.clear()
    
    
    cam:attach()
        love.graphics.draw(background, 0, 0, 0, bgScaleX + 1 , bgScaleY + 1)
    

        local camX, camY = cam:position()
        local screenWidth, screenHeight = love.graphics.getDimensions()
       
        local demonScaleX = 2.5
        
        if demon.isDead and demon.deathAnimationPlayed then
            demon.anim:gotoFrame(#demon.anim.frames)
            demon.anim:draw(demon.spritesheet, demon.x - demon.w - 80, demon.y - 50, nil, demonScaleX, 2.5, 55, 60)
        else
            demon.anim:draw(demon.spritesheet, demon.x - demon.w - 80, demon.y - 50, nil, demonScaleX, 2.5, 55, 60)
        end

        local scaleX = movingRight and 2.5 or -2.5
        if player.isDead and player.deathAnimationPlayed then
            player.anim:gotoFrame(#player.anim.frames)
            player.anim:draw(player.spritesheet, player.x, player.y, nil, scaleX, 2.5, 55, 60)
        else
            player.anim:draw(player.spritesheet, player.x, player.y, nil, scaleX, 2.5, 55, 60)
        end
        
    cam:detach()

    local width = player.heartEmpty:getWidth()
    love.graphics.draw(player.headUI, 20, 80 , nil , 10)
    for i = 1, player.maxHealth do
        local offset = (i-1) * (width + 50) 
        if player.currentHealth >= i then
            love.graphics.draw(player.heartFull, 270 + offset, 150, nil , 3.5)
        else
            love.graphics.draw(player.heartEmpty, 270 + offset, 150, nil, 3.5)
        end
    end
    
    love.graphics.printf(
    "FPS: " .. love.timer.getFPS(), 
    10, 
    10,
    200,
    "left"

)
end

function checkCollision(ob1, ob2)

	if ob1.x > ob2.x + ob2.w - 1 or
	ob1.y > ob2.y + ob2.h - 1 or
	ob2.x > ob1.x + ob1.w - 1 or
	ob2.y > ob1.y + ob1.h - 1
	then
	
        return false            
    	else
        return true      
		
    end
end

--INTRO
-- PROJECT TITLE: Lucys Castle 
-- NAME: Ali Raza
-- Github Username: aliraza241
-- Country: Pakistan
-- City: Karachi
-- Date Recorded: 20th June 2024

