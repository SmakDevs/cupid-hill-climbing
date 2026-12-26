-- Menu (Adding here coz new lua files don't work properly)
local gameState = "menu"
local selectedCar = 1
local totalcoins = 0
local runcoins = 0
local rewardAdded = false
-- Menu functionality
local leftbutton = {x = 180, y = 250, w = 50, h = 50}
local rightbutton = {x = 570, y = 250, w = 50, h = 50}
local playButton = {x = 300, y = 430, w = 200, h = 60}
-- Multiple Cars
local cars = {
  {type = "rectangle", price = 0, owned = true},
  {type = "triangle", price = 100, owned = false},
  {type = "square", price = 300, owned = false}
}
-- Distance and Currency
local distance = 0
local coins = 0
local startX = 400
-- Fuel
local fuel = 100
local maxFuel = 100
local fuelDrain = 5
local fuelItems = {}
local nextFuel = 3500
local fuelSpawndistance = 3500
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

function generateTerrain() --------------------------------------------
  local newY = love.math.random(350, 480)
  lasTerrainX = lasTerrainX + terrainSpacing
  table.insert(terrain, {lasTerrainX, newY})
  rebuildTerrain()
end

function spawnFuel() ------------------------------------------------
  local x = nextFuel
  local y = 350
  for i = 1, #terrain - 1 do
    local x1 = terrain[i][1]
    local y1 = terrain[i][2]
    local x2 = terrain[i + 1][1]
    local y2 = terrain[i + 1][2]
    if x >= x1 and x <= x2 then
      local t = (x - x1) / (x2 - x1)
      y = y1 + (y2 - y1) * t -20
      break
    end
  end
    table.insert(fuelItems, {x = x, y = y, collected = false})
end

function rebuildTerrain() ----------------------------------------------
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

function drawSelectedCar() ------------------------------------
  local car = cars[selectedCar]
  love.graphics.setColor(0.9, 0.2, 0.2)
  if car.type == "rectangle" then
    love.graphics.rectangle("fill", 330, 210, 140, 60)
  elseif car.type == "triangle" then
    love.graphics.polygon("fill", 400, 190, 320, 270, 480, 270)
  elseif car.type == "square" then
    love.graphics.rectangle("fill", 350, 190, 100, 100)
  end
end

function drawMenu() -------------------------------------------
  love.graphics.setFont(smalltext)
  love.graphics.setColor(0.12, 0.12, 0.14)
  love.graphics.rectangle("fill", 0, 0, 800, 600)
  love.graphics.setColor(1, 1, 1)
  love.graphics.printf("Coins: " .. totalcoins, 0, 30, 800, "center")
  love.graphics.printf("Car Select", 0, 100, 800, "center")
  drawSelectedCar()
  love.graphics.printf("<", leftbutton.x, rightbutton.y, leftbutton.w, "center")
  love.graphics.printf(">", rightbutton.x, rightbutton.y, rightbutton.w, "center")
  love.graphics.printf("PLAY", 0, 450, 800, "center")
end

function love.load() -----------------------------------------
  love.physics.setMeter(64)
  world = love.physics.newWorld(0, 9.81*64, true)
  -- Imports
  smalltext = love.graphics.newFont("PressStart2P-Regular.ttf", 24)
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
  -- Menu
  if gameState == "menu" then
    drawMenu()
    return
  end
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
  -- Fuel
  for i, item in ipairs(fuelItems) do
    if not item.collected then
      love.graphics.setColor(0.9, 0.05, 0.05)
      love.graphics.rectangle("fill", item.x - 12, item.y - 15, 24, 30)
      love.graphics.setColor(1, 0, 0)
      love.graphics.rectangle("fill", item.x - 4, item.y - 8, 8, 16)
    end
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
  love.graphics.setColor(0, 0, 0)
  love.graphics.print("FUEL", 20, 48)
  -- Distance N Currency
  love.graphics.setColor(0, 0, 0)
  love.graphics.print("DISTANCE: " .. distance .. " m", 20, 80)
  love.graphics.print("COINS: " .. coins .. " $", 20, 105)
end

function love.update(dt) -----------------------------------------------
  -- Game Over
  if gameover then
    return
  end
  -- Fuel Drain
  if fuel > 0 and (love.keyboard.isDown("d") or love.keyboard.isDown("a") or love.keyboard.isDown("right") or love.keyboard.isDown("left")) then
    fuel = fuel - fuelDrain * dt
    fuel = math.max(0, fuel)
  end
  if fuel <= 0 then
    gameover = true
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
  else
    car.joint1:setMotorSpeed(0)
    car.joint2:setMotorSpeed(0)
  end
  world:update(dt)
  -- Collect Fuel
  for i, item in ipairs(fuelItems) do
    if not item.collected then
      local carX, carY = car.body:getPosition()
      local distance = math.sqrt((carX - item.x)^2 + (carY - item.y)^2)
      if distance < 60 then
        item.collected = true
        fuel = math.min(maxFuel, fuel + 50)
      end
    end
  end
  -- Crash Flip Over
  local angle = car.body:getAngle()
  local normalAngle = math.atan2(math.sin(angle), math.cos(angle))
  if math.abs(normalAngle) >= (math.rad(160) or math.rad(170) or math.rad(150)) then
    gameover = true
  end
  -- Camera
  local carX = car.body:getX()
  cameraX = math.max(0, carX - 400)
  distance = math.max(0, math.floor((carX - startX) / 10))
  coins = math.floor(distance / 100)
  if car.body:getX() + 800 > lasTerrainX then
    generateTerrain()
  end
  if car.body:getX() >  nextFuel - 800 and nextFuel < lasTerrainX then
    spawnFuel()
    nextFuel = nextFuel + fuelSpawndistance
  end
end

function love.keypressed(key) ----------------------------------
  if key == "r" and gameover then
    love.event.quit("restart")
  end
end

function love.mousepressed(x, y, button) ----------------------------
  if button == 1 and gameState == "menu" then
    if x >= leftbutton.x and x <= leftbutton.x + leftbutton.w and y >= leftbutton.y and y <= leftbutton.y + leftbutton.h then
      selectedCar = selectedCar - 1
      if selectedCar < 1 then
        selectedCar = #cars
      end
    end
    if x > rightbutton.x and x <= rightbutton.x + rightbutton.w and y >= rightbutton.y and y <= rightbutton.y + rightbutton.h then
      selectedCar = selectedCar + 1
      if selectedCar > #cars then
        selectedCar = 1
      end
    end
  end
end
