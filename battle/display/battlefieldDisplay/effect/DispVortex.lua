local DispVortex = class("DispVortex", BattleCls.CBattlefieldDisplay, BattleCls.CEventDispatcher)

function DispVortex:Init(node, velocity, radius, altitude, avatatInProbability, seekVal, gravityVal)
    BattleCls.CBattlefieldDisplay.Init(self, node)
    BattleCls.CEventDispatcher.Init(self, self)

    self.velocity = velocity
    self.radius = radius
    self.altitude = altitude
    self.avatatInProbability = avatatInProbability

    self.targetTroops = {}
    self.avatarsInVortex = {}

    self.cores = {}
    local core
    for i = 1, 6 do
        core = BattleCls.CDispVehicleAdapter.new()
        core:Init(BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.NODE), "vortex core", 1, 200, nil, 100)
        
        table.insert(self.cores, core)

        core:SetHeight(self.altitude * (1 + math.random() * 0.3 - 0.15))
        self:AddChild(core)
    end

    self.theta = 0

    self.avatarInVortexFunc = function(troopEntity, avatar)
        local avatatInProbability
        if avatar.dead then
            avatatInProbability = 1
        else
            avatatInProbability = self.avatatInProbability
        end

        if math.random() <= avatatInProbability then
            if nil == avatar:GetProxy() then
                local proxy = BattleCls.CDispAvatarVortexedProxy.new()
                proxy:Init(self, function()
                    assert(iskindof(avatar:GetProxy(), "DispAvatarVortexedProxy"))
                    avatar:SetProxy(nil)
                    avatar:CheckAndSetProxyForDeadState_()

                    table.removebyvalue(self.avatarsInVortex, avatar)

                    if nil == next(self.avatarsInVortex) then
                        self:Dispatch(BattleConstants.EventType.VORTEX_ALL_AVATARS_DEAD)
                    end
                end, seekVal, gravityVal)

                avatar:SetProxy(proxy)

                table.insert(self.avatarsInVortex, avatar)
            end
        end
    end

    self.sortAvatarsFunc = function(node1, node2)   -- sort avatar with me
        local avatar = nil
        local isNode1Avatar = nil
        if self == node1.owner and false ~= table.indexof(self.avatarsInVortex, node2.owner) then
            avatar = node2.owner
            isNode1Avatar = true
        elseif self == node2.owner and false ~= table.indexof(self.avatarsInVortex, node1.owner) then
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

function DispVortex:Dispose()
    table.removebyvalue(BattleStage.SkyEffectSortFuncs, self.sortAvatarsFunc)

    self.avatarsInVortex = nil
    self.targetTroops = nil

    for _, core in pairs(self.cores) do
        core:LeaveParent()
        core:Dispose()
    end
    self.cores = {}

    BattleCls.CEventDispatcher.Dispose(self)
    BattleCls.CBattlefieldDisplay.Dispose(self)
end

function DispVortex:Update(delta)
    BattleCls.CBattlefieldDisplay.Update(self, delta)

    self.theta = self.theta + self.velocity * delta

    local core, pos
    for i = 1, #self.cores do
        core = self.cores[1]
        pos = cc.pMul(cc.p(math.cos(self.theta + math.pi / #self.cores * (i - 1)), math.sin(self.theta + math.pi / #self.cores * (i - 1))), self.radius)
        core:SetPosSandbox(pos)
    end
end

function DispVortex:Stop()
    for i = #self.avatarsInVortex, 1, -1 do
        self.avatarsInVortex[i]:GetProxy():Finish()
    end

    self:SetTargetTroops({})
end

function DispVortex:SetTargetTroops(targetTroops)
    local troopEntity

    for _, troopEntity in pairs(self.targetTroops) do
        troopEntity:RemoveEventListener(BattleConstants.EventType.HERO_TO_DIE, self.avatarInVortexFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.SOLDIER_TO_DIE, self.avatarInVortexFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.HERO_TO_HITTED, self.avatarInVortexFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.SOLDIER_TO_HITTED, self.avatarInVortexFunc)

        troopEntity:GetDisplay().showTextNodeOnHero = troopEntity._showTextNodeOnHero
        troopEntity._showTextNodeOnHero = nil
    end

    self.targetTroops = {}

    for _, troopEntity in pairs(targetTroops) do
        table.insert(self.targetTroops, troopEntity)
    end

    for _, troopEntity in pairs(self.targetTroops) do
        troopEntity:AddEventListener(BattleConstants.EventType.HERO_TO_DIE, self.avatarInVortexFunc)
        troopEntity:AddEventListener(BattleConstants.EventType.SOLDIER_TO_DIE, self.avatarInVortexFunc)
        troopEntity:AddEventListener(BattleConstants.EventType.HERO_TO_HITTED, self.avatarInVortexFunc)
        troopEntity:AddEventListener(BattleConstants.EventType.SOLDIER_TO_HITTED, self.avatarInVortexFunc)

        troopEntity._showTextNodeOnHero = troopEntity:GetDisplay().showTextNodeOnHero
        troopEntity:GetDisplay().showTextNodeOnHero = true
    end
end

function DispVortex:GetAvatarsNum()
    return #self.avatarsInVortex
end

function DispVortex:GetOneCore()
    return self.cores[math.random(#self.cores)]
end

return DispVortex