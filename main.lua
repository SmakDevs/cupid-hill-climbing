-- Menu (Adding here coz new lua files don't work properly)
local gameState = "menu"
local selectedCar = 1
local totalcoins = 0
local runcoins = 0
local rewardAdded = false
-- Low Fuel
local lowfuel = false
local fuelwarningtimer = 0
local warningalpha = 0
-- Menu functionality
local leftbutton = {x = 180, y = 250, w = 50, h = 50}
local rightbutton = {x = 570, y = 250, w = 50, h = 50}
local playButton = {x = 300, y = 430, w = 200, h = 60}
local mapleftbutton = {x = 180, y = 250, w = 50, h = 50}
local maprightbutton = {x = 570, y =250, w= 50, h = 50}
local mapPlayButton = {x = 300, y = 450, w = 200, h = 60}
local mapBackButton = {x = 300, y = 530, w = 200, h = 50}
-- Multiple Cars
local cars = {
  {type = "rectangle", price = 0, owned = true},
  {type = "triangle", price = 10, owned = false},
  {type = "square", price = 30, owned = false}
}
-- Multiple Maps
local maps = {
  {name = "Green Hills", price = 0, owned = true,
   sky = {0.53, 0.81, 0.98}, grass = {0.25, 0.7, 0.2}, ground = {0.4, 0.25, 0.12}},
  {name = "Desert", price = 10, owned = false,
   sky = {0.95, 0.76, 0.45}, grass = {0.85, 0.55, 0.15}, ground = {0.55, 0.32, 0.16}},
  {name = "Snow", price = 30, owned = false,
   sky = {0.65, 0.82, 0.95}, grass = {0.85, 0.93, 1}, ground = {0.65, 0.7, 0.75}},
  {name = "Volcano", price = 60, owned = false,
   sky = {0.25, 0.12, 0.12}, grass = {0.95, 0.25, 0.05}, ground = {0.2, 0.12, 0.12}}
}
local selectedMap = 1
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
-- Music
local currentMusic = nil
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
  {1700, 380}
}
local lasTerrainX = 1700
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

function resetGame() ------------------------------------------
  terrain = {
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
  lasTerrainX = 1300
  rebuildTerrain()
  car.body:setPosition(400, 300)
  car.body:setAngle(0)
  car.body:setLinearVelocity(0, 0)
  car.body:setAngularVelocity(0)
  car.wheel1:setPosition(365, 330)
  car.wheel1:setLinearVelocity(0, 0)
  car.wheel1:setAngularVelocity(0)
  car.wheel2:setPosition(435, 330)
  car.wheel2:setLinearVelocity(0, 0)
  car.wheel2:setAngularVelocity(0)
  fuel = maxFuel
  fuelItems = {}
  nextFuel = 3500
  distance = 0
  coins = 0
  cameraX = 0
  gameover = false
  rewardAdded = false
  lowfuel = false
  fuelwarningtimer = 0
  warningalpha = 0
  warning:stop()
end

function updateMusic() ------------------------------------------
  if currentMusic and not currentMusic:isPlaying() then
    if currentMusic == backmusic then
      currentMusic = backmusic2
    elseif currentMusic == backmusic2 then
      currentMusic = backmusic1
    else
      currentMusic = backmusic2
    end
    currentMusic:play()
  end
end

function drawSelectedCar() ------------------------------------
  local image = car1
  if selectedCar == 2 then
    image = car2
  elseif selectedCar == 3 then
    image = car3
  end
  love.graphics.setColor(1, 1, 1)
  local scale = math.min(180 / image:getWidth(), 120 / image:getHeight())
  love.graphics.draw(image, 400, 240, 0, scale, scale, image:getWidth()/2, image:getHeight()/2)
end

function applySelectedCar() ------------------------------------------
  local selected = cars[selectedCar]
  car.fixture:destroy()
  car.shape:release()
  if selected.type == "rectangle" then
    car.shape = love.physics.newRectangleShape(100, 30)
  elseif selected.type == "triangle" then
    car.shape = love.physics.newPolygonShape(-50, 15, 0, -30, 50, 15)
  elseif selected.type == "square" then
    car.shape = love.physics.newRectangleShape(70, 50)
  end
  car.fixture = love.physics.newFixture(car.body, car.shape, 1)
  car.type = selected.type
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
  local selected = cars[selectedCar]
  love.graphics.setColor(0.2, 0.65, 0.25)
  love.graphics.rectangle("fill", playButton.x, playButton.y, playButton.w, playButton.h)
  love.graphics.setColor(1, 1, 1)
  if selected.owned then
    love.graphics.printf("PLAY", playButton.x, playButton.y + 18, playButton.w, "center")
  else
    love.graphics.printf("BUY: " .. selected.price, playButton.x, playButton.y + 18, playButton.w, "center")
  end
end

function drawMapMenu()
  love.graphics.setFont(smalltext)
  love.graphics.setColor(0.12, 0.12, 0.14)
  love.graphics.rectangle("fill", 0, 0, 800, 600)
  love.graphics.setColor(1, 1, 1)
  love.graphics.printf("Coins: " .. totalcoins, 0, 30, 800,"center")
  love.graphics.printf("Select Map", 0, 100, 800, "center")
  love.graphics.printf("<", mapleftbutton.x, mapleftbutton.y, mapleftbutton.w, "center")
  love.graphics.printf(">", maprightbutton.x, maprightbutton.y, maprightbutton.w, "center")
  local selected = maps[selectedMap]
  local image = selected.image
  local scale = math.min(400 / image:getWidth(), 220 / image:getHeight())
  love.graphics.setColor(1, 1, 1)
  love.graphics.draw(
    image,
    400, 270,
    0,
    scale, scale,
    image:getWidth()/2,
    image:getHeight()/2
  )
  love.graphics.setColor(1, 1, 1)
  love.graphics.printf(selected.name, 0, 385, 800, "center")
  love.graphics.setColor(0.2, 0.65, 0.25)
  love.graphics.rectangle("fill", mapPlayButton.x, mapPlayButton.y, mapPlayButton.w, mapPlayButton.h)
  love.graphics.setColor(1, 1, 1)
  if selected.owned then
    love.graphics.printf("PLAY", mapPlayButton.x, mapPlayButton.y + 18, mapPlayButton.w, "center")
  else
    love.graphics.printf("BUY: " .. selected.price, mapPlayButton.x, mapPlayButton.y + 18, mapPlayButton.w, "center")
  end
  love.graphics.setColor(0.5, 0.2, 0.2)
  love.graphics.rectangle("fill", mapBackButton.x, mapBackButton.y, mapBackButton.w, mapBackButton.h)
  love.graphics.setColor(1, 1, 1)
  love.graphics.setFont(smalltext)
  love.graphics.printf("BACK", mapBackButton.x, mapBackButton.y + 17, mapBackButton.w, "center")
end

function love.load() -----------------------------------------
  love.physics.setMeter(64)
  world = love.physics.newWorld(0, 9.81*64, true)
  -- Imports
  smalltext = love.graphics.newFont("PressStart2P-Regular.ttf", 24)
  smalltext1 = love.graphics.newFont("PressStart2P-Regular.ttf", 14)
  -- Assests
  car1 = love.graphics.newImage("sprites/car1.png")
  car2 = love.graphics.newImage("sprites/car2.png")
  car3 = love.graphics.newImage("sprites/car3.png")
  fuelcan = love.graphics.newImage("sprites/fuel.png")
  fuelwarning = love.graphics.newImage("sprites/lowfuel.png")
  GreenHills = love.graphics.newImage("maps/default map1.png")
  Desert = love.graphics.newImage("maps/desert map2.png")
  Snow = love.graphics.newImage("maps/snow map3.png")
  Volcano = love.graphics.newImage("maps/volcano map4.png")
  -- Map Load
  maps[1].image = GreenHills
  maps[2].image = Desert
  maps[3].image = Snow
  maps[4].image = Volcano
  -- Music
  local backmusicSuccess, backmusicSource = pcall(love.audio.newSource, "music/backgroundmusic.mp3", "stream")
  if backmusicSuccess then
    backmusic = backmusicSource
    backmusic:setLooping(false)
    backmusic:setVolume(0.6)
    backmusic:play()
    currentMusic = backmusic
  else
    backmusic = nil
    print("Background Music Error: " .. tostring(backmusicSource))
  end
  backmusic1 = love.audio.newSource("music/backgroundmusic.mp3", "stream")
  backmusic2 = love.audio.newSource("music/background1.mp3", "stream")
  backmusic1:setVolume(0.6)
  backmusic2:setVolume(0.6)
  backmusic1:setLooping(false)
  backmusic2:setLooping(false)
  warning = love.audio.newSource("music/warning.mp3", "static")
  warning:setVolume(0.3)
  warning:setLooping(true)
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
  -- Map Menu
  if gameState == "mapselect" then
    drawMapMenu()
    return
  end
  -- Camera and Sky
  local selected = maps[selectedMap]
  love.graphics.setColor(selected.sky)
  love.graphics.rectangle("fill", 0, 0, 800, 600)
  love.graphics.push()
  love.graphics.translate(-cameraX, 0)
  -- Ground
  love.graphics.setColor(selected.ground)
  for i = 1, #terrain - 1 do
    love.graphics.polygon("fill",
      terrain[i][1], terrain[i][2],
      terrain[i + 1][1], terrain[i + 1][2],
      terrain[i + 1][1], 600,
      terrain[i][1], 600
    )
  end
  -- Grass Line
  love.graphics.setColor(selected.grass)
  love.graphics.setLineWidth(12)
  for i = 1, #terrain - 1 do
    love.graphics.line(
      terrain[i][1], terrain[i][2],
      terrain[i + 1][1], terrain[i + 1][2]
    )
  end
  -- Fuel
  for i, item in ipairs(fuelItems) do
    if not item.collected then
      love.graphics.setColor(1, 1, 1)
      local scale = 0.035
      love.graphics.draw(fuelcan, item.x, item.y, 0, scale, scale, fuelcan:getWidth()/2, fuelcan:getHeight()/2)
    end
  end
  -- Car
  local x, y = car.body:getPosition()
  local angle = car.body:getAngle()
  local image = car1
  if car.type == "triangle" then
    image = car2
  elseif car.type == "square" then
    image = car3
  end
  love.graphics.setColor(1, 1, 1)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(angle)
  local scale = math.min(130 / image:getWidth(), 65 / image:getHeight())
  love.graphics.draw(image, 0, 0, 0, scale, scale, image:getWidth()/2, image:getHeight()/2)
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
    love.graphics.printf("Press M to Return to Menu", cameraX, 300, 800, "center")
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
  love.graphics.setFont(smalltext1)
  love.graphics.setColor(0, 0, 0)
  love.graphics.print("DISTANCE: " .. distance .. " m", 20, 80)
  love.graphics.print("COINS: " .. coins .. " $", 20, 105)
  -- Low Fuel
  if lowfuel then
    love.graphics.setColor(1, 0, 0, warningalpha * 0.3)
    love.graphics.rectangle("fill", 0, 0, 800, 600)
    love.graphics.setColor(1, 1, 1, warningalpha)
    love.graphics.draw(fuelwarning, 400, 330, 0, 0.2, 0.2, fuelwarning:getWidth()/2, fuelwarning:getHeight()/2)
  end
end

function love.update(dt) -----------------------------------------------
  -- Background Music
  updateMusic()
  -- Gameplay
  if gameState ~= "game" then
    return
  end
  -- Game Over
  if gameover then
    if warning:isPlaying() then
      warning:stop()
    end
    if not rewardAdded then
      runcoins = coins
      totalcoins = totalcoins + runcoins
      rewardAdded = true
    end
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
  -- Low Fuel
  if fuel <= maxFuel * 0.25 and fuel > 0 then
    lowfuel = true
    fuelwarningtimer = fuelwarningtimer + dt
    warningalpha = (math.sin(fuelwarningtimer * 5) + 1) / 2
    if not warning:isPlaying() then
      warning:play()
    end
  else
    lowfuel = false
    fuelwarningtimer = 0
    warningalpha = 0
    if warning:isPlaying() then
      warning:stop()
    end
  end
  -- Crash Flip Over
  local angle = car.body:getAngle()
  local normalAngle = math.atan2(math.sin(angle), math.cos(angle))
  if math.abs(normalAngle) >= math.rad(120) then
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
  if car.body:getX() > nextFuel - 800 and nextFuel < lasTerrainX then
    spawnFuel()
    nextFuel = nextFuel + fuelSpawndistance
  end
end

function love.keypressed(key) ----------------------------------
  if key == "m" and gameover then
    if not rewardAdded then
      runcoins = coins
      totalcoins = totalcoins + runcoins
      rewardAdded = true
    end
    resetGame()
    gameState = "menu"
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
    if x >= rightbutton.x and x <= rightbutton.x + rightbutton.w and y >= rightbutton.y and y <= rightbutton.y + rightbutton.h then
      selectedCar = selectedCar + 1
      if selectedCar > #cars then
        selectedCar = 1
      end
    end
    if x >= playButton.x and x <= playButton.x + playButton.w and y >= playButton.y and y <= playButton.y + playButton.h then
      local selected = cars[selectedCar]
      if selected.owned then
        gameState = "mapselect"
      elseif totalcoins >= selected.price then
        totalcoins = totalcoins - selected.price
        selected.owned = true
      end
    end

  elseif button == 1 and gameState == "mapselect" then
    if x >= mapleftbutton.x and x <= mapleftbutton.x + mapleftbutton.w and y >= mapleftbutton.y and y <= mapleftbutton.y + mapleftbutton.h then
      selectedMap = selectedMap - 1
      if selectedMap < 1 then
        selectedMap = #maps
      end
    end

    if x >= maprightbutton.x and x <= maprightbutton.x + maprightbutton.w and y >= maprightbutton.y and y <= maprightbutton.y + maprightbutton.h then
      selectedMap = selectedMap + 1
      if selectedMap > #maps then
        selectedMap = 1
      end
    end

    if x >= mapPlayButton.x and x <= mapPlayButton.x + mapPlayButton.w and y >= mapPlayButton.y and y <= mapPlayButton.y + mapPlayButton.h then
      local selected = maps[selectedMap]
      if selected.owned then
        applySelectedCar()
        resetGame()
        gameState = "game"
      elseif totalcoins >= selected.price then
        totalcoins = totalcoins - selected.price
        selected.owned = true
      end
    end

    if x >= mapBackButton.x and x <= mapBackButton.x + mapBackButton.w and y >= mapBackButton.y and y <= mapBackButton.y + mapBackButton.h then
      gameState = "menu"
    end
  end
end
