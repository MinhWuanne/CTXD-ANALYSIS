local EntityTroopBase = class("EntityTroopBase", BattleCls.CBattlefieldEntity, BattleCls.CEventDispatcher)

function EntityTroopBase:Init(troop, troopDisplayClass)
    BattleCls.CBattlefieldEntity.Init(self)

    self.troop = troop
    self.formationType = BattleConstants.FormationType.NORMAL

    BattleCls.CEventDispatcher.Init(self, self)

    self:InitDisplay_(troopDisplayClass)

    self.moveSpeed = 400
    self.teleportSpeed = 6000
end

function EntityTroopBase:InitDisplay_(troopDisplayClass)
    self.display = troopDisplayClass.new()
    self.display:Init(self)
end

function EntityTroopBase:Dispose()
    self.troop = nil
    self.formationType = nil

    self.moveSpeed = nil
    self.teleportSpeed = nil

    self:Dispatch(BattleConstants.EventType.TROOP_DISPOSED)

    BattleCls.CEventDispatcher.Dispose(self)
    BattleCls.CBattlefieldEntity.Dispose(self)
end

function EntityTroopBase:Update(delta)
    BattleCls.CBattlefieldEntity.Update(self, delta)
end

------------------------------------------------

function EntityTroopBase:GetLoc()
    return self.troop.loc
end

function EntityTroopBase:GetSide()
    return self.troop.side
end

function EntityTroopBase:GetId()
    return self.troop.id
end

function EntityTroopBase:GetData()
    return self.troop
end

------------------------------------------------

function EntityTroopBase:GetFormationType()
    return self.formationType
end

------------------------------------------------

function EntityTroopBase:MoveInSandbox(targetPos, duration, ease, easeParams, playMoveAction, callback, ...)
    local speed
    if duration < 0 then
        if -1 == duration then
            speed = self.moveSpeed 
            duration = cc.pGetLength(cc.pSub(self:GetPosSandbox(), targetPos)) / speed
        elseif -2 == duration then
            speed = self.teleportSpeed 
            duration = cc.pGetLength(cc.pSub(self:GetPosSandbox(), targetPos)) / speed
        else
            speed = 0
            duration = 0
        end
    end

    local args = {...}
    local function OnArrived()
        if true == playMoveAction then
            self.display:Idle(true)
        end

        if nil ~= callback then
            callback(unpack(args))
        end
    end

    local function MoveSelf(callback)
        BattleCls.CBattlefieldEntity.MoveInSandbox(self, targetPos, duration, ease, easeParams, callback)
    end

    local function PlayAvatars(callback)
        if true == playMoveAction then
            local dir = 1
            if targetPos.y < self:GetPosSandbox().y then
                dir = 5
            end

            local uneven = duration > 2

            if true == uneven then
                self.display:Move(dir, true, cc.pSub(targetPos, self:GetPosSandbox()), speed, duration, callback)
            else
                self.display:Move(dir, false)
                if nil ~= callback then callback() end
            end
        else
            if nil ~= callback then callback() end
        end
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFuncsCallbackLast({MoveSelf}, {PlayAvatars})
    funcChain:Run(OnArrived)

    return duration
end

function EntityTroopBase:StopMoveInSandbox(blockActionOverEvent, resetDir)
    BattleCls.CBattlefieldEntity.StopMoveInSandbox(self, blockActionOverEvent)
    self.display:Idle(resetDir)
end

------------------------------------------------

function EntityTroopBase:ChangeLoc(newLoc, move, callback)
    local oldLoc = self:GetLoc()

    self.troop:SetLoc(newLoc)

    self:Dispatch(BattleConstants.EventType.TROOP_LOC_CHANGED, oldLoc, newLoc)

    if true == move then
        self:MoveToMyPos(true, callback)
    end
end

function EntityTroopBase:MoveToMyPos(byChangingLoc, callback)
    return self:MoveInSandbox(BattleConfig.GetTroopPos(self:GetLoc()), -1, nil, nil, true, callback)
end

------------------------------------------------

function EntityTroopBase:Hurt(damage, crit, extraDamage, specialEffects, attackerPos, hitParams, dieParams, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
    self.troop.hp = self.troop.hp - damage
    if self.troop.hp < 0 then self.troop.hp = 0 end

    self:Dispatch(BattleConstants.EventType.TROOP_HP_CHANGED, self.troop.hp, {["damage"] = damage})

    self.display:Hurt(damage, crit, extraDamage, false, specialEffects, attackerPos, hitParams, dieParams, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
end

function EntityTroopBase:Die(damage, crit, extraDamage, specialEffects, attackerPos, dieParams, realDie, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
    self.troop.hp = self.troop.hp - damage
    if self.troop.hp < 0 then self.troop.hp = 0 end

    if true == realDie then
        self.troop.dead = true

        self:Dispatch(BattleConstants.EventType.TROOP_DIE)
    end

    self:Dispatch(BattleConstants.EventType.TROOP_HP_CHANGED, self.troop.hp, {["damage"] = damage})
    
    self.display:Hurt(damage, crit, extraDamage, true, specialEffects, attackerPos, nil, dieParams, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
end

function EntityTroopBase:Recover(recover, callback)
    self.troop.hp = self.troop.hp + recover

    self:Dispatch(BattleConstants.EventType.TROOP_HP_CHANGED, self.troop.hp, {["recover"] = recover})

    self.display:Recover(recover, false, callback)
end

function EntityTroopBase:Revive(recover, callback)
    assert(not self.troop.dead)

    self.troop.hp = self.troop.hp + recover

    self:Dispatch(BattleConstants.EventType.TROOP_HP_CHANGED, self.troop.hp, {["recover"] = recover})

    self.display:Recover(recover, true, callback)
end

------------------------------------------------

function EntityTroopBase:HeroDialog(content, callback)
    self.display:HeroDialog(content, callback)
end

function EntityTroopBase:HeroShutUp()
    self.display:HeroShutUp()
end

return EntityTroopBase