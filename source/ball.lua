Ball = CharacterObject:extend()

function Ball:new(asset, x, y, max_speed, scene_scale_on_hit, paddle_scale_on_hit, sfx_paddle, sfx_wall)
    Ball.super.new(self, asset, x, y, max_speed, 1)

    math.randomseed(os.time()) -- Set the seed to current time
    local randomPositiveOrNegative = -1 + math.random(0,1) * 2  -- If math.random = 0, vel.y = -1, if math.random = 1, vel.y = 1

    self.velocity.x = -self.max_speed
    self.velocity.y = randomPositiveOrNegative * self.max_speed

    -- How much the scene and paddle should scale upon collision with the ball
    self.scene_scale_on_hit = scene_scale_on_hit
    self.paddle_scale_on_hit = paddle_scale_on_hit

    self.sfx_paddle = sfx_paddle
    self.sfx_wall = sfx_wall
    
    self.reacted_with_paddle_collision = false
end

function Ball:update(dt) 
    Ball.super.update(self, dt)
    Ball.collisionReaction(
        self,
        scene.edges.right, 
        scene.edges.bottom, 
        paddle, 
        scene_frame.position.x + deadline * scene.scale, 
        scene.position.y
    )
end

function Ball:collisionReaction(right_edge, bottom_edge, paddle, deadline, top_edge)
    local pass_wall = Ball.super.checkPassWall(self, right_edge, bottom_edge, deadline, top_edge)

    if Ball.checkCollision(self, paddle) or pass_wall then
        local collision_right_hitbox = Ball.checkCollision(self, paddle.hitbox.right)
        local collision_vertical_hitbox = Ball.checkCollision(self, paddle.hitbox.up) or Ball.checkCollision(self, paddle.hitbox.down)
        
        if not self.reacted_with_paddle_collision and Ball.checkCollision(self, paddle) then
            paddle.scale = paddle.scale + self.paddle_scale_on_hit
            self.sfx_paddle:play()

            if collision_right_hitbox then -- Left or right edge
                self.reacted_with_paddle_collision = true -- Take not whether or not reacted with paddle collision
                self.velocity.x = self.velocity.x * -1 -- Reverse x motion
            elseif collision_vertical_hitbox then -- Top or bottom edge
                self.reacted_with_paddle_collision = true -- Take not whether or not reacted with paddle collision
                self.velocity.y = self.velocity.y * -1 -- Reverse y motion
            end
        elseif not Ball.checkCollision(self, paddle) then
            self.reacted_with_paddle_collision = false
        end
        
        if pass_wall then
            scene.scale = scene.scale + self.scene_scale_on_hit
    
            if pass_wall == 1 then
                self.sfx_wall:play()
                self.velocity.x = self.velocity.x * -1 -- Reverse x motion
            elseif pass_wall == 2 or pass_wall == 4 then
                self.sfx_wall:play()
                self.velocity.y = self.velocity.y * -1 -- Reverse y motion
            elseif pass_wall == 3 then
                game_state = 0
            end
        end
    end
end

--function Ball:bounce(axis, double_check_enabled)
--    if axis = "x" then
--        self.velocity.x = self.velocity.x * -1 -- Reverse x motion
--
--        local position_next_frame = {
--            x = 
--        }
--        local instance_next_frame = Shape
--        if 
--    
--    if axis = "y" then 
--        self.velocity.x = self.velocity.y * -1 -- Reverse y motion
--end
