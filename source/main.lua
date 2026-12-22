-- Keys will be set to loaded version of string when game starts
local sprites = {
    paddle = "assets/paddle.png",
    apple = "assets/apple.png",
    watermelon = "assets/watermelon.png",
    cactus = "assets/cactus.png",

    scene_frame = "assets/scene_frame.png",
    scene = "assets/scene.png",

    background = "assets/background.png"
}

sounds = {
    bounce1 = love.audio.newSource("assets/bounce1.wav", "static"),
    bounce2 = love.audio.newSource("assets/bounce2.wav", "static"),
    bounce3 = love.audio.newSource("assets/bounce3.wav", "static"),
    bounce4 = love.audio.newSource("assets/bounce4.wav", "static"),
    bounce5 = love.audio.newSource("assets/bounce5.wav", "static"),
    bounce6 = love.audio.newSource("assets/bounce6.wav", "static"),
}

local milestones = {12, 20, 30}

-- Note: These lengths are defined given that the scene's scale is 1. If not, scale these lengths accordingly
left_margin = 5 -- Margin to the left of the paddle.
deadline = 1 -- Game over when a ball passes this point. 

game_state = 0 -- When off: only paddle moves; When on: paddle and ball moves.
points = 0

debug = 0

function love.load()
    -- Setup assets
    for i,v in pairs(sprites) do
        sprites[i] = love.graphics.newImage(v)
    end

    -- Setup classes
    Object = require "classic"
    require "shape"
    ---
    require "character_object"
    ---
    require "ball"

    initialiseObjects()
    paddle_load()
end

function love.update(dt)
    if game_state == 0 then
        initialiseObjects()
    elseif game_state == 1 then
        points = points + 0.01
        scene:update(dt)
        scene_frame:update(dt)
        paddle:update(dt)
        apple_1:update(dt)

        if points >= milestones[1] then
            apple_2:update(dt)
            if points >= milestones[2] then
                watermelon_1:update(dt)
                if points >= milestones[3] then
                    cactus_1:update(dt)
                end
            end
        end

        scene_process()
        paddle_process()
    end

    debug_table = {
        debug = tostring(debug),
        paddle_position_y = paddle.position.y,
        scene_scale = scene.scale,
        paddle_scale = paddle.scale,
    }

    if paddle.hitbox.right then
        debug_table.paddle_hitbox_x = paddle.hitbox.right.position.x
    end
end

function love.draw()
    love.graphics.draw(sprites.background)
    scene:draw()
    paddle:draw()
    scene_frame:draw()

    apple_1:draw()

    if points >= milestones[1] then
        apple_2:draw()
        if points >= milestones[2] then
            watermelon_1:draw()
            if points >= milestones[3] then
                cactus_1:draw()
            end
        end
    end
--
    --love.graphics.print(
    --    {{67,1,0}, tableToString(debug_table)}
    --)

    local font = love.graphics.newFont("assets/Rustyne.ttf", 50)

    love.graphics.setFont(font)
    love.graphics.print({{0.4, 0.35, 0.25}, math.floor(points)}, 10, 550)

    if game_state == 0 then
        love.graphics.print({{0.4, 0.35, 0.25}, "PRESS SPACE TO START"}, 410, 540)
    end
end
function initialiseObjects()
    scene = CharacterObject(sprites.scene, 0, 0, 0, 3)
    scene:center()

    scene_frame = CharacterObject(sprites.scene_frame, 0, 0, 0, 3)
    scene_frame:center()

    paddle = CharacterObject(
        sprites.paddle, 
        0, -- Will be set later
        300,
        7,
        1
    )

    updatePaddlePosition()

    apple_1 = Ball(sprites.apple, 500, 300, 1.5, 0.02, 0, sounds.bounce1, sounds.bounce2)
    apple_2 = Ball(sprites.apple, 500, 300, 1.5, 0.02, 0, sounds.bounce1, sounds.bounce2)
    watermelon_1 = Ball(sprites.watermelon, 500, 300, 0.5, 0.05, 0.2, sounds.bounce3, sounds.bounce4)
    cactus_1 = Ball(sprites.cactus, 400, 300, 1.2, -0.03, -0.01, sounds.bounce5, sounds.bounce6)
end

function love.keypressed(key)
    if key == "space" then
        game_state = 1;        
        points = 0;
    end
end
--- # Scene ---
function scene_process()
    scene_frame.scale = scene.scale

    scene:center()
    scene_frame:center()
end
--- # Paddle ---

function paddle_load()
    updatePaddlePosition()
end

function paddle_process()
    paddle.hitbox = {
        right = Shape(paddle.width, 0, 1, paddle.height, 1),
        down = Shape(0, paddle.height, paddle.width, 1, 1),
        up = Shape(0, 0, 1, paddle.width, 1)
    }

    -- Update position
    updatePaddlePosition()

    -- Wrapping

    if paddle.edges.bottom < scene.position.y then 
        -- Warp to bottom edge when over top edge
        paddle.position.y = scene.edges.bottom - 1
    end

    if paddle.position.y > scene.edges.bottom then
        -- Warp to top edge when under bottom edge
        paddle.position.y = scene.position.y - paddle.height + 1
    end

    -- Input

    paddle.velocity.y = 0

    if love.keyboard.isDown("w") or love.keyboard.isDown("up") then
        -- Move up
        paddle.velocity.y =  -paddle.max_speed-- * paddle.render-scale
    end

    if love.keyboard.isDown("s") or love.keyboard.isDown("down") then
        -- Move down
        paddle.velocity.y = paddle.max_speed-- * paddle.render-scale
    end
end

function updatePaddlePosition()
    paddle.position.x = scene.position.x + left_margin * scene.scale
end

-- # General functions --

function tableToString(table)
    local string = ""

    for name, value in pairs(table) do 
        string = string .. name .. ": " .. tostring(value) .. ", "
    end

    return string
end


--- # Useless Shit ---

function shoot(object, distance, degrees)
    --             /
    --          x / y
    -- __________/0___________
    --               
    -- x:  distance, y: degrees
    --

    object.velocity.x = distance * math.cos(math.rad(degrees))
    object.velocity.y = distance * math.sin(math.rad(degrees))
end


function pointTowardsDegrees(object, x, y)
    -- Returns the angle (in degrees) that an object needs to face in order to point towards a point.

    --   |\
    --   | \
    -- y | 0\
    --   ----
    --     x
    
    local x_difference = math.abs(object.position.x - x) 
    local y_difference = math.abs(object.position.y - y)

    local right_triangle_degrees = math.deg(math.atan(y_difference/x_difference))

    -- But then our result would be limited in the range >= 0 and < 90
    -- Therefore, we categorise the points into 4 types, by using the object as an origin, and splitting the screen into quadrants
    --
    --    q = 2  |     q = 1
    -- ----------0--------------
    --           | 
    --   q = 3   |     q = 4
    -- 
    --

    local quadrant

    if y < object.position.y then -- Point is on top of the object
        if x > object.position.x then -- Point is on the top right quadrant
            quadrant = 1
        elseif x < object.position.x then -- Point is on the top left quadrant
            quadrant = 2
        else -- Point is directly above the object
            return 90
        end

    elseif y > object.position.y then -- Point is below the object
        if x < object.position.x then -- Point is on the bottom left quadrant
            quadrant = 3
        elseif x > object.position.x then -- Point is on the bottom right quadrant
            quadrant = 4
        else -- Point is directly below the object
            return 270
        end 

    elseif x < object.position.x then -- Point is directly to the left of the object
        return 180
    elseif x > object.position.x then -- Point is directly to the right of the object
        return 0
    end

    -- Then, we can add increments of 90 to our result according to which quadrant.
    local increment = 90 * (quadrant -1)

    if quadrant == 1 or quadrant == 3 then
        return right_triangle_degrees + increment
    else
        -- Note that we use the complementary angle for quadrants 2 and 4 here.
        local complementary = 90 - right_triangle_degrees 
        return complementary + increment
    end 
end
