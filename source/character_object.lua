CharacterObject = Shape:extend()

function CharacterObject:new(asset, x, y, max_speed, scale)
    self.asset = asset
    
    -- Each hitbox in this table is a Shape. 
    -- The initial position and dimensions is relative to the CharacterObject,
    -- and the position table will later be set to a global value
    self.hitbox = {}
    
    -- Assets' size are drawn 8 times bigger than the actual object dimensions to preserve quality
    self.render_scale = scale/8 

    self.velocity = {
        x = 0,
        y = 0
    }
    self.max_speed = max_speed

    local width = asset:getWidth() / 8
    local height = asset:getHeight() / 8

    CharacterObject.super.new(self, x, y, width, height, scale)
end

function CharacterObject:update(dt)
    CharacterObject.super.update(self, dt)
    self.render_scale = self.scale / 8

    -- Movement

    self.position.x = self.position.x + self.velocity.x
    self.position.y = self.position.y + self.velocity.y

    -- Sync hitbox
 
    for i,shape in pairs(self.hitbox) do
        if shape.position then
            -- Update hitbox position and size
            shape.position.x = self.position.x + shape.initial_position.x * self.scale
            shape.position.y = self.position.y + shape.initial_position.y * self.scale
            
            -- Update hitbox edges
            self.setEdges(shape)
        end
    end 
end

function CharacterObject:draw()
    love.graphics.draw(self.asset, self.position.x, self.position.y, 0, self.render_scale, self.render_scale)
end

function CharacterObject:checkPassWall(right_edge, bottom_edge, left_edge, top_edge)
    -- Check if object has passed an edge of the wall

    CharacterObject.super.setEdges(self) -- Make sure edges are accurate

    if self.edges.right > right_edge then -- Passed right edge
        return 1
    elseif self.edges.bottom > bottom_edge then -- Passed bottom edge
        return 2
    elseif self.position.x < left_edge then-- Passed left edge
        return 3
    elseif self.position.y < top_edge then -- Passed top edge
        return 4
    else
        return false
    end

end
