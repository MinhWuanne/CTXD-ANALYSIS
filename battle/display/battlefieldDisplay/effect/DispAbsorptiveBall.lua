local DispAbsorptiveBall = class("DispAbsorptiveBall", BattleCls.CBattlefieldDisplay, BattleCls.CEventDispatcher)

function DispAbsorptiveBall:Init(node, velocity, radius, avatatInProbability, absorbilityVal, explosionVal, gravityVal)
    BattleCls.CBattlefieldDisplay.Init(self, node)
    BattleCls.CEventDispatcher.Init(self, self)

    self.velocity = velocity
    self.radius = radius

    self.avatatInProbability = avatatInProbability

    self.targetTroops = {}
    self.avatarsAbsorbed = {}

    self.absorbingPoses = {}

    self.theta = 0

    self.avatarAbsorbedFunc = function(troopEntity, avatar)
        local avatatInProbability
        if avatar.dead then
            avatatInProbability = 1
        else
            avatatInProbability = self.avatatInProbability
        end

        if math.random() <= avatatInProbability then
            if nil == avatar:GetProxy() then
                local proxy = BattleCls.CDispAvatarAbsorbedProxy.new()
                proxy:Init(self, function()
                    assert(iskindof(avatar:GetProxy(), "DispAvatarAbsorbedProxy"))
                    avatar:SetProxy(nil)
                    avatar:CheckAndSetProxyForDeadState_()

                    table.removebyvalue(self.avatarsAbsorbed, avatar)

                    if nil == next(self.avatarsAbsorbed) then
                        self:Dispatch(BattleConstants.EventType.ABSORPTIVE_BALL_ALL_AVATARS_DEAD)
                    end
                end, absorbilityVal, explosionVal, gravityVal)

                avatar:SetProxy(proxy)

                table.insert(self.avatarsAbsorbed, avatar)
            end
        end
    end

    self.clearDisposedTargetTroopFunc = function(troopEntity)
        if true == self.disposed then return end

        table.removebyvalue(self.targetTroops, troopEntity)

        local avatar
        for i = #self.avatarsAbsorbed, 1, -1 do
            avatar = self.avatarsAbsorbed[i]
            if avatar.owner.owner == troopEntity then
                self.avatarsAbsorbed[i]:GetProxy():Finish(true)
            end
        end
    end

    self.sortAvatarsFunc = function(node1, node2)   -- sort avatar with me
        local avatar = nil
        local isNode1Avatar = nil
        if self == node1.owner and false ~= table.indexof(self.avatarsAbsorbed, node2.owner) then
            avatar = node2.owner
            isNode1Avatar = true
        elseif self == node2.owner and false ~= table.indexof(self.avatarsAbsorbed, node1.owner) then
            avatar = node1.owner
            isNode1Avatar = false
        end

        if nil == avatar then return nil end
        
        if avatar:GetWorldPosSandbox().y > self:GetWorldPosSandbox().y then
            return isNode1Avatar
        else
            return not isNode1Avatar
        end 
    end

    table.insert(BattleStage.SkyEffectSortFuncs, self.sortAvatarsFunc)

    self:Update(0)
end

function DispAbsorptiveBall:Dispose()
    table.removebyvalue(BattleStage.SkyEffectSortFuncs, self.sortAvatarsFunc)

    self.avatarsAbsorbed = nil
    self.targetTroops = nil

    for _, posInfo in pairs(self.absorbingPoses) do
        posInfo.node:LeaveParent()
        posInfo.node:Dispose()
    end
    self.absorbingPoses = nil

    BattleCls.CEventDispatcher.Dispose(self)
    BattleCls.CBattlefieldDisplay.Dispose(self)
end

function DispAbsorptiveBall:Update(delta)
    BattleCls.CBattlefieldDisplay.Update(self, delta)

    self.theta = self.theta + self.velocity * delta

    for _, posInfo in pairs(self.absorbingPoses) do
        posInfo.node:SetPosSandbox(cc.p(
            posInfo.initPos.x * math.cos(self.theta) + posInfo.initPos.y * math.sin(self.theta),
            posInfo.initPos.y * math.cos(self.theta) - posInfo.initPos.x * math.sin(self.theta)))
    end
end

function DispAbsorptiveBall:Stop()
    for i = #self.avatarsAbsorbed, 1, -1 do
        self.avatarsAbsorbed[i]:GetProxy():Finish()
    end

    self:SetTargetTroops({})
end

function DispAbsorptiveBall:SetTargetTroops(targetTroops)
    local troopEntity

    for _, troopEntity in pairs(self.targetTroops) do
        troopEntity:RemoveEventListener(BattleConstants.EventType.HERO_TO_DIE, self.avatarAbsorbedFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.SOLDIER_TO_DIE, self.avatarAbsorbedFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.HERO_TO_HITTED, self.avatarAbsorbedFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.SOLDIER_TO_HITTED, self.avatarAbsorbedFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_DISPOSED, self.clearDisposedTargetTroopFunc)

        troopEntity:GetDisplay().showTextNodeOnHero = troopEntity._showTextNodeOnHero
        troopEntity._showTextNodeOnHero = nil
    end

    self.targetTroops = {}

    for _, troopEntity in pairs(targetTroops) do
        table.insert(self.targetTroops, troopEntity)
    end

    for _, troopEntity in pairs(self.targetTroops) do
        troopEntity:AddEventListener(BattleConstants.EventType.HERO_TO_DIE, self.avatarAbsorbedFunc)
        troopEntity:AddEventListener(BattleConstants.EventType.SOLDIER_TO_DIE, self.avatarAbsorbedFunc)
        troopEntity:AddEventListener(BattleConstants.EventType.HERO_TO_HITTED, self.avatarAbsorbedFunc)
        troopEntity:AddEventListener(BattleConstants.EventType.SOLDIER_TO_HITTED, self.avatarAbsorbedFunc)
        troopEntity:AddEventListener(BattleConstants.EventType.TROOP_DISPOSED, self.clearDisposedTargetTroopFunc)

        troopEntity._showTextNodeOnHero = troopEntity:GetDisplay().showTextNodeOnHero
        troopEntity:GetDisplay().showTextNodeOnHero = true
    end
end

function DispAbsorptiveBall:GetAvatarsNum()
    return #self.avatarsAbsorbed
end

function DispAbsorptiveBall:GetAbsorbingPos()
    local posNode = BattleCls.CDispVehicleAdapter.new()
    posNode:Init(nil, "absorbing pos", 1, 200, nil, 100)

    local phi = math.random(0, 360) / 180 * math.pi
    local theta = math.random(0, 180) / 180 * math.pi
    local pos = cc.vec3(
        self.radius * math.sin(theta) * math.cos(phi),
        self.radius * math.sin(theta) * math.sin(phi),
        self.radius * math.cos(theta))
    posNode:SetPosSandbox(cc.p(pos.x, pos.y))
    posNode:SetHeight(pos.x)

    table.insert(self.absorbingPoses, {node = posNode, initPos = pos})

    return posNode
end

return DispAbsorptiveBall