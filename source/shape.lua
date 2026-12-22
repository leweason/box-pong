Shape = Object:extend()

function Shape:new(x, y, width, height, scale)
    self.initial_position = {
        x = x,
        y = y
    }

    self.position = {
        x = x,
        y = y
    }

    self.scale = scale

    self.width = width
    self.height = height

    self.global_width = width * scale
    self.global_height = height * scale
end

function Shape:update(dt)
    Shape.setEdges(self)
    self.global_width = self.width * self.scale
    self.global_height = self.height * self.scale
end

function Shape:draw()
    love.graphics.rectangle("line", self.position.x, self.position.y, self.width, self.height)
end

function Shape:setEdges()
    self.edges = {
        right = self.position.x + self.global_width,
        bottom = self.position.y + self.global_height
    }
end

function Shape:center()
    self.position.x = 400 - self.global_width / 2
    self.position.y = 300 - self.global_height / 2
end


function Shape:checkCollision(shape)
    -- Make sure edges are accurate
    self:setEdges()
    Shape.setEdges(shape)

    local x_collision = self.edges.right >= shape.position.x and self.position.x <= shape.edges.right -- true when a's right edge crosses b's left edge, while a's left edge doesn't
    local y_collision = self.edges.bottom >= shape.position.y and self.position.y <= shape.edges.bottom -- true when a's bottom edge crosses b's top edge, while a's top edge doesn't

    return x_collision and y_collision
end
