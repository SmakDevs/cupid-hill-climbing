-- Fuel
local fuel = 100
local maxFuel = 100
local fuelDrain = 3
-- Game Over
local gameover = false
local crashAngle = math.pi
-- Camera
local cameraX = 0
-- Up and Down Hills
local terrain = {
  {0, 475},
  {200, 475},
  {300, 430},
  {400, 450},
  {500, 380},
  {600, 420},
  {700, 350},
  {900, 400},
  {1100, 450},
  {1300, 380}
}
local lasTerrainX = 1300
local terrainSpacing = 200
local terrainHeight = 450

function generateTerrain()
  local newY = love.math.random(350, 480)
  lasTerrainX = lasTerrainX + terrainSpacing
  table.insert(terrain, {lasTerrainX, newY})
  rebuildTerrain()
end

function rebuildTerrain()
  terrainFixture:destroy()
  terrainShape:release()
  local terrainPoints = {}
  for i = 1, #terrain do
    table.insert(terrainPoints, terrain[i][1])
    table.insert(terrainPoints, terrain[i][2])
  end
  terrainShape = love.physics.newChainShape(false, unpack(terrainPoints))
  terrainFixture = love.physics.newFixture(terrainBody, terrainShape)
end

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
  car.wheel1Fixture:setFriction(2)
  car.wheel2Fixture:setFriction(2)
  -- Joints
  car.joint1 = love.physics.newRevoluteJoint(car.body, car.wheel1, 365, 330, false)
  car.joint2 = love.physics.newRevoluteJoint(car.body, car.wheel2, 435, 330, false)
  car.joint1:setMotorEnabled(true)
  car.joint2:setMotorEnabled(true)
  car.joint1:setMaxMotorTorque(5000)
  car.joint2:setMaxMotorTorque(5000)
  -- Terrain Hills
  terrainBody = love.physics.newBody(world, 0, 0, "static")
  local terrainPoints = {}
  for i = 1, #terrain do
    table.insert(terrainPoints, terrain[i][1])
    table.insert(terrainPoints, terrain[i][2])
  end
  terrainShape = love.physics.newChainShape(false, unpack(terrainPoints))
  terrainFixture = love.physics.newFixture(terrainBody, terrainShape)
end

function love.draw() ----------------------------------------------
  -- Camera and Sky
  love.graphics.setColor(0.53, 0.81, 0.98)
  love.graphics.rectangle("fill", 0, 0, 800, 600)
  love.graphics.push()
  love.graphics.translate(-cameraX, 0)
  -- Ground
  love.graphics.setColor(0.3, 0.7, 0.3)
  for i = 1, #terrain - 1 do
    love.graphics.polygon("fill",
      terrain[i][1], terrain[i][2],
      terrain[i + 1][1], terrain[i + 1][2],
      terrain[i + 1][1], 600,
      terrain[i][1], 600
    )
  end
  love.graphics.setColor(0.45, 0.25, 0.12)
  for i = 1, #terrain - 1 do
    love.graphics.line(
      terrain[i][1], terrain[i][2],
      terrain[i + 1][1], terrain[i + 1][2]
    )
  end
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
  -- GameOver
  if gameover then
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", cameraX, 0, 800, 600)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("GAME OVER", cameraX, 250, 800, "center")
    love.graphics.printf("Press R to retry", cameraX, 300, 800, "center")
  end
  love.graphics.pop()
  -- Fuel Bar
  love.graphics.setColor(0, 0, 0, 0.5)
  love.graphics.rectangle("fill", 20, 20, 204, 24)
  love.graphics.setColor(0.2, 0.9, 0.2)
  love.graphics.rectangle("fill", 22, 22, 200 * (fuel / maxFuel), 20)
  love.graphics.setColor(1, 1, 1)
  love.graphics.print("FUEL", 20, 48)
end

function love.update(dt) -----------------------------------------------
  -- Fuel Drain
  if fuel > 0 and (love.keyboard.isDown("d") or love.keyboard.isDown("a") or love.keyboard.isDown("right") or love.keyboard.isDown("left")) then
    fuel = fuel - fuelDrain * dt
    fuel = math.max(0, fuel)
  end
  -- Game Over
  if gameover then
    return
  end
  if fuel > 0 then
    if love.keyboard.isDown("d") then
    car.joint1:setMotorSpeed(30)
    car.joint2:setMotorSpeed(30)
  elseif love.keyboard.isDown("a") then
    car.joint1:setMotorSpeed(-30)
    car.joint2:setMotorSpeed(-30)
  elseif love.keyboard.isDown("right") then
    car.joint1:setMotorSpeed(30)
    car.joint2:setMotorSpeed(30)
  elseif love.keyboard.isDown("left") then
    car.joint1:setMotorSpeed(-30)
    car.joint2:setMotorSpeed(-30)
  else
    car.joint1:setMotorSpeed(0)
    car.joint2:setMotorSpeed(0)
    end
  end
  world:update(dt)
  -- Crash Flip Over
  local angle = car.body:getAngle()
  local normalAngle = math.atan2(math.sin(angle), math.cos(angle))
  if math.abs(normalAngle) >= math.rad(170) then
    gameover = true
  end
  -- Camera
  local carX = car.body:getX()
  cameraX = math.max(0, carX - 400)
  if car.body:getX() + 800 > lasTerrainX then
    generateTerrain()
  end
end

function love.keypressed(key)
  if key == "r" and gameover then
    love.event.quit("restart")
  end
end
