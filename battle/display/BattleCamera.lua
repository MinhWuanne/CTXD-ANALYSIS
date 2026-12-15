local BattleCamera = class("BattleCamera")

function BattleCamera:ctor(fieldOfView, pos, rotate, scaleBase, scaleByDistance, scaleRatio, heightRatio, lookAt)
    self.pos = pos
    self.scaleBase = scaleBase or 1
    self.rotate = rotate / 180 * math.pi or 0
    self.scaleByDistance = scaleByDistance or false
    self.scaleRatio = scaleRatio or 0
    self.heightRatio = heightRatio or 1
    self.lookAt = lookAt or cc.p(0, 0)

    self.camera = cc.Camera:createPerspective(fieldOfView, wolf.SystemData:GetDefaultScreenW() / wolf.SystemData:GetDefaultScreenH(), 100, 4000)
    self.camera:retain()

    self.camera:setPosition3D(self.pos)

    self.SCALE_THRESHOLD_Y = wolf.SystemData:GetDefaultScreenH() * 0.5
    self.SCALE_THRESHOLD_DISTANCE = math.sqrt(self:GetDistanceSquared(cc.p(0, 0), 0))

    self.SCREEN_W_SCALE = wolf.SystemData:GetScaleX()
    self.SCREEN_H_SCALE = wolf.SystemData:GetScaleY()
    self.SCREEN_CENTER = cc.p(wolf.SystemData:GetScreenW() / 2, wolf.SystemData:GetScreenH() / 2)

    self.ATMOSPHERIC_TRANS_THRESHOLD_Y = wolf.SystemData:GetScreenH() * 1
    self.ATMOSPHERIC_TRANS = 0.2

    self.posCache = {}

    self.camera:lookAt(cc.vec3(self.lookAt.x, 0, -self.lookAt.y))
end

function BattleCamera:Dispose()
    self.camera:release()
    self.camera = nil

    self.posCache = nil
end

function BattleCamera:LookAt(lookAt)
    self.lookAt = cc.p(lookAt)
    self.camera:lookAt(cc.vec3(self.lookAt.x, 0, -self.lookAt.y))
end

function BattleCamera:GetCCCamera()
    return self.camera
end

function BattleCamera:GetPosCamera(worldPosSandbox, height)
    if nil == height then height = 0 end

    local x = math.round(worldPosSandbox.x)
    local y = math.round(worldPosSandbox.y)
    height = math.round(height * self.scaleBase)

    local posWithoutHeight
    if nil ~= self.posCache[x] and nil ~= self.posCache[x][y] then
        posWithoutHeight = self.posCache[x][y]
    else
        posWithoutHeight = self.camera:project(cc.vec3(x, 0, -y))
        posWithoutHeight.x = posWithoutHeight.x / self.SCREEN_W_SCALE
        posWithoutHeight.y = posWithoutHeight.y / self.SCREEN_H_SCALE
        if nil == self.posCache[x] then
            self.posCache[x] = {}
        end
        self.posCache[x][y] = posWithoutHeight
    end
        
    local heightVal = 0
    if 0 ~= height then
        heightVal = self:GetScaleCamera(worldPosSandbox, 0).x * height * self.heightRatio
    end

--    if 0 ~= height then
--        local posWithHeight = self.camera:project(cc.vec3(x, -height, -y))
--        posWithHeight.x = posWithHeight.x / self.SCREEN_W_SCALE
--        posWithHeight.y = posWithHeight.y / self.SCREEN_H_SCALE
--        heightVal = (posWithHeight.y - posWithoutHeight.y) * self.heightRatio
--    end

    if 0 == self.rotate then
--        return cc.p(posWithoutHeight.x, posWithoutHeight.y + heightVal)
        return cc.p(posWithoutHeight.x, posWithoutHeight.y), heightVal
    else
        local p = cc.pSub(posWithoutHeight, self.SCREEN_CENTER)
        local posWithoutHeightRotate = cc.p(
            p.x * math.cos(self.rotate) - p.y * math.sin(self.rotate),
            p.x * math.sin(self.rotate) + p.y * math.cos(self.rotate))
        posWithoutHeightRotate = cc.pAdd(posWithoutHeightRotate, self.SCREEN_CENTER)
        return cc.p(posWithoutHeightRotate.x, posWithoutHeightRotate.y), heightVal
    end
end

function BattleCamera:GetScaleCamera(worldPosSandbox, height)
    local scale = self.scaleBase

    if false == self.scaleByDistance then
        local posCamera = self:GetPosCamera(worldPosSandbox, height)
        if posCamera.y > self.SCALE_THRESHOLD_Y then
            scale = self.scaleBase - self.scaleRatio * (posCamera.y - self.SCALE_THRESHOLD_Y)
        end
    else
        local distanceSquared = self:GetDistanceSquared(worldPosSandbox, height)
        if distanceSquared > self.SCALE_THRESHOLD_DISTANCE then
            scale = self.scaleBase - self.scaleRatio * (math.sqrt(distanceSquared) - self.SCALE_THRESHOLD_DISTANCE) / self.SCREEN_H_SCALE
        end
    end

    return cc.p(scale, scale)
end

function BattleCamera:GetDistanceSquared(worldPosSandbox, height)
    return  (worldPosSandbox.x - self.camera:getPositionX()) ^ 2 +
            (-height - self.camera:getPositionX()) ^ 2 +
            (-worldPosSandbox.y - self.camera:getPositionX()) ^ 2
end

return BattleCamera