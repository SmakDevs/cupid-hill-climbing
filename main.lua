function love.load() -----------------------------------------
  love.physics.setMeter(64)
  world = love.physics.newWorld(0, 9.81*64, true)
  -- Car
  car = {}
  car.body = love.physics.newBody(world, 400, 300, "dynamic")
  car.shape = love.physics.newRectangleShape(100, 30)
  car.fixture = love.physics.newFixture(car.body, car.shape, 1)
  -- Wheels
  car.wheel1 = love.physics.newBody(world, 365, 330, "dynamic")
  car.wheel1Shape = love.physics.newCircleShape(18)
  car.wheel1Fixture = love.physics.newFixture(car.wheel1, car.wheel1Shape, 1)
  car.wheel2 = love.physics.newBody(world, 435, 330, "dynamic")
  car.wheel2Shape = love.physics.newCircleShape(18)
  car.wheel2Fixture = love.physics.newFixture(car.wheel2, car.wheel2Shape, 1)
  -- Joints
  car.joint1 = love.physics.newWheelJoint(car.body, car.wheel1, 365, 330, 0, 1, false)
  car.joint2 = love.physics.newWheelJoint(car.body, car.wheel2, 435, 330, 0, 1, false)
  car.joint1:setMotorEnabled(true)
  car.joint2:setMotorEnabled(true)
  car.joint1:setMaxMotorTorque(1000)
  car.joint2:setMaxMotorTorque(1000)
  -- Ground
  ground = love.physics.newBody(world, 400, 500, "static")
  groundshape = love.physics.newRectangleShape(800, 50)
  groundfixture = love.physics.newFixture(ground, groundshape)
end

function love.draw() ----------------------------------------------
  -- Ground
  love.graphics.setColor(0.3, 0.7, 0.3)
  love.graphics.rectangle("fill", 0, 475, 800, 50)
  -- Car
  local x, y = car.body:getPosition()
  local angle = car.body:getAngle()
  love.graphics.setColor(0.9, 0.2, 0.2)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(angle)
  love.graphics.rectangle("fill", -50, -15, 100, 30)
  love.graphics.pop()
  -- Wheels
  local x1, y1 = car.wheel1:getPosition()
  local x2, y2 = car.wheel2:getPosition()
  love.graphics.setColor(0.1, 0.1, 0.1)
  love.graphics.circle("fill", x1, y1, 18)
  love.graphics.circle("fill", x2, y2, 18)
end

function love.update(dt) -----------------------------------------------
  if love.keyboard.isDown("d") then
    car.joint1:setMotorSpeed(-15)
    car.joint2:setMotorSpeed(-15)
  elseif love.keyboard.isDown("a") then
    car.joint1:setMotorSpeed(15)
    car.joint2:setMotorSpeed(15)
  else
    car.joint1:setMotorSpeed(0)
    car.joint2:setMotorSpeed(0)
  end
  world:update(dt)
end
