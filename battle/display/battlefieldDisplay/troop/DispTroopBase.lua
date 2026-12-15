local DispTroopBase = class("DispTroopBase", BattleCls.CBattlefieldDisplay, BattleCls.CBattlefieldDisplayEffectExtend)

function DispTroopBase:Init(owner, heroActionPath, soldierActionPath, idleActionEnabled, heroClass, soldierClass)
    self.owner = owner
    self.type = owner:GetData().type

    self.heroClass = heroClass
    self.soldierClass = soldierClass

    BattleCls.CBattlefieldDisplay.Init(self, nil, "Troop-" .. tostring(self:GetLoc()))

    self.layerAvatars = BattleCls.CBattlefieldDisplay.new()
    self.layerAvatars:Init(nil, "troop avatars")
    self:AddChildAt(self.layerAvatars, 1)

    BattleCls.CBattlefieldDisplayEffectExtend.Init(self, true)

    self.layerAvatars.autoSortChildren = true
    self.layerAvatars.scalePerspectiveEnabled = BattleConfig.AVATAR_PERSPECTIVE_SCALE

    self.hero = nil
    self.soldiers = {}
    self.soldierNumMax = 0

    self.avatarsOutOfFormationMarked = {}
    self.avatarsOutOfFormationAlready = {}

    self.HERO_ACTION_RES_PATH = heroActionPath or "Data/Art/Action/role/hero/"
    self.SOLDIER_ACTION_RES_PATH = soldierActionPath or "Data/Art/Action/role/soldier/"
    if nil == idleActionEnabled then idleActionEnabled = true end
    self.idleActionEnabled = idleActionEnabled

    self.formation = BattleConfig.GetTroopFormation(self.owner:GetData().type, self.owner:GetFormationType(), self:GetSide())

    self:CreateAvatars_(heroClass, soldierClass)

    self.allAvatarsIdle = false
    self.beingHittedNum = 0
    self.waitingAllHitFinishToDie = false
    self.skillingsNum = 0
    
    self:Idle()

    if BattleConstants.Side.ATT == self:GetSide() then
        self.nodeBattlefield.sortLevel = -99
    else
        self.nodeBattlefield.sortLevel = 99
    end
end

function DispTroopBase:Dispose()
    for _, avatar in pairs(self.avatarsOutOfFormationAlready) do
        BattleStage.RemoveNodeAuto(avatar, true)
    end
    self.avatarsOutOfFormationAlready = nil
    self.avatarsOutOfFormationMarked = nil

    self.hero = nil
    self.soldiers = nil

    self.formation = nil

    self.owner = nil

    self.allAvatarsIdle = nil
    self.beingHittedNum = nil
    self.waitingAllHitFinishToDie = nil
    self.skillingsNum = nil

    self.HERO_ACTION_RES_PATH = nil
    self.SOLDIER_ACTION_RES_PATH = nil
    self.idleActionEnabled = nil

    self.heroClass = nil
    self.soldierClass = nil

    BattleCls.CBattlefieldDisplayEffectExtend.Dispose(self)
    BattleCls.CBattlefieldDisplay.Dispose(self)
end

function DispTroopBase:Update(delta)
    BattleCls.CBattlefieldDisplay.Update(self, delta)
    BattleCls.CBattlefieldDisplayEffectExtend.Update(self, delta)

    for _, avatar in pairs(self.avatarsOutOfFormationAlready) do
        if avatar.darkValue ~= self.darkValue then
            avatar.darkValue = self.darkValue
            avatar.colorChanged = true
        end
    end

    if false == self.allAvatarsIdle and 0 == self.beingHittedNum and 0 == self.skillingsNum then
        if BattleMgr.IStateIdle == self.hero.stateMachine:GetCurState() then
            local allSoldiersIdle = true
            for _, soldier in pairs(self.soldiers) do
                if BattleMgr.IStateIdle ~= soldier.stateMachine:GetCurState() then
                    allSoldiersIdle = false
                    break
                end
            end
            if true == allSoldiersIdle then
                self.allAvatarsIdle = true
                self.owner:Dispatch(BattleConstants.EventType.TROOP_ALL_AVATARS_IDLE)
            end
        end
    end
end

function DispTroopBase:UpdatePosPerspective_(autoUpdateScale)
    if #self.avatarsOutOfFormationMarked > 0 then
        self:DoPutMarkedAvatarsOutOfFormation_()
    end
    BattleCls.CBattlefieldDisplay.UpdatePosPerspective_(self, autoUpdateScale)
end

function DispTroopBase:Show()
    BattleCls.CBattlefieldDisplay.Show(self)
    BattleCls.CBattlefieldDisplayEffectExtend.Show(self)

    if false ~= table.indexof(self.avatarsOutOfFormationAlready, self.hero) then
        self.hero:Show()
    else
        BattleCls.CBattlefieldDisplayEffectExtend.Show(self.hero)
    end
end

function DispTroopBase:Hide()
    BattleCls.CBattlefieldDisplay.Hide(self)
    BattleCls.CBattlefieldDisplayEffectExtend.Hide(self)

    if false ~= table.indexof(self.avatarsOutOfFormationAlready, self.hero) then
        self.hero:Hide()
    else
        BattleCls.CBattlefieldDisplayEffectExtend.Hide(self.hero)
    end
end

function DispTroopBase:DarkenByModal(darkValue, duration)
    BattleCls.CBattlefieldDisplay.DarkenByModal(self, darkValue, duration)
    BattleCls.CBattlefieldDisplayEffectExtend.DarkenByModal(self, darkValue, duration)

    if false ~= table.indexof(self.avatarsOutOfFormationAlready, self.hero) then
        self.hero:DarkenByModal(darkValue, duration)
    else
        BattleCls.CBattlefieldDisplayEffectExtend.DarkenByModal(self.hero, darkValue, duration)
    end

    self.owner:Dispatch(BattleConstants.EventType.TROOP_DARKEN_BY_MODAL, darkValue, duration)
end

function DispTroopBase:LightByModal(duration)
    BattleCls.CBattlefieldDisplay.LightByModal(self, duration)
    BattleCls.CBattlefieldDisplayEffectExtend.LightByModal(self, duration)

    if false ~= table.indexof(self.avatarsOutOfFormationAlready, self.hero) then
        self.hero:LightByModal(duration)
    else
        BattleCls.CBattlefieldDisplayEffectExtend.LightByModal(self.hero, duration)
    end

    self.owner:Dispatch(BattleConstants.EventType.TROOP_LIGHT_BY_MODAL, duration)
end

function DispTroopBase:FadeIn(duration, callback)
    BattleCls.CBattlefieldDisplay.FadeIn(self, duration, callback)
    BattleCls.CBattlefieldDisplayEffectExtend.FadeIn(self, duration)
end

function DispTroopBase:FadeOut(duration, callback)
    BattleCls.CBattlefieldDisplay.FadeOut(self, duration, callback)
    BattleCls.CBattlefieldDisplayEffectExtend.FadeOut(self, duration)
end

function DispTroopBase:CreateAvatars_()
    self:CreateHero_()

    self.soldierNumMax = #self.formation - 1

    local soldier = nil
    local hp = self.owner:GetData().hp
    if hp < 0 then hp = 0 end
    local soldierNum = math.ceil(hp / self.owner:GetData().hpMax * self.soldierNumMax)
    if soldierNum > self.soldierNumMax then
        soldierNum = self.soldierNumMax
    end
    
    for i = 1, soldierNum do
        self:CreateSoldier_(i)
    end
end

function DispTroopBase:CreateHero_()
    self.hero = nil ~= self.heroClass and self.heroClass.new() or BattleCls.CDispHero.new()

    local actionFileName = self.owner:GetData().isSoldierTroop and "invisible" or self.owner:GetData().heroPic
    self.hero:Init(self, self.HERO_ACTION_RES_PATH, actionFileName, self.idleActionEnabled)

    local scale
    if self.owner:GetData().isBossTroop then
        scale = cc.p(BattleConfig.Boss.SCALE_MULTIPLE, BattleConfig.Boss.SCALE_MULTIPLE)
    else
        scale = cc.p(BattleConfig.Hero.SCALE_MULTIPLE, BattleConfig.Hero.SCALE_MULTIPLE)
    end
    if self.owner:GetData().is_big then -- 
        scale.x = scale.x * 1.6
        scale.y = scale.y * 1.6
    end
    self.hero:SetDefaultScale(scale)

    self.layerAvatars:AddChild(self.hero)
    self.hero:SetPosSandbox(self:GetAvatarPosInFormation(self.hero))

    self.hero:ChangeStateIdle_()
end

function DispTroopBase:CreateSoldier_(soldierIdx)
    local soldier = self.soldierClass and self.soldierClass.new() or BattleCls.CDispAvatar.new()
    soldier:Init(self, self.SOLDIER_ACTION_RES_PATH, self.owner:GetData().soldierPic, BattleConstants.AvatarType.SOLDIER, self.type, soldierIdx, self.idleActionEnabled)

    table.insert(self.soldiers, soldier)

    local scale
    if self.owner:GetData().isResourceTroop then
        scale = cc.p(BattleConfig.Soldier.SCALE_MULTIPLE_RESOURCE, BattleConfig.Soldier.SCALE_MULTIPLE_RESOURCE)
    else
        scale = cc.p(BattleConfig.Soldier.SCALE_MULTIPLE, BattleConfig.Soldier.SCALE_MULTIPLE)    
    end
    soldier:SetDefaultScale(scale)

    self.layerAvatars:AddChild(soldier)
    soldier:SetPosSandbox(self:GetAvatarPosInFormation(soldier))

    soldier:ChangeStateIdle_()

    return soldier
end

----------------------------------------------------

function DispTroopBase:GetHero() 
    return self.hero
end

function DispTroopBase:GetSoldiers()
    return self.soldiers
end

function DispTroopBase:GetLoc()
    return self.owner:GetLoc()
end

function DispTroopBase:GetSide()
    return self.owner:GetSide()
end

----------------------------------------------------

function DispTroopBase:SetSkilling(skilling, skillType)
    if skilling then
        self.skillingsNum = self.skillingsNum + 1
    else
        assert(self.skillingsNum > 0)
        self.skillingsNum = self.skillingsNum - 1
    end
end

----------------------------------------------------

function DispTroopBase:Idle(resetDir)
    if true == resetDir then self.hero:ResetDir() end
    self.hero:PlayIdle()

    for _, soldier in pairs(self.soldiers) do
        if true == resetDir then soldier:ResetDir() end
        soldier:PlayIdle()
    end
end

function DispTroopBase:Move(dir, uneven, displacement, speed, duration, unevenCallback)
    if nil ~= dir then self.hero:SetDir(dir) end
    self.hero:PlayMove()

    for _, soldier in pairs(self.soldiers) do
        if nil ~= dir then soldier:SetDir(dir) end
        soldier:PlayMove()
    end

    if true == uneven then
        local unevenNum = 1 + #self.soldiers
        local unevenFinishNum = 0 

        local function OnSoldierUnevenFinished(avatar, soldierIdx)
            avatar:PlayIdle()

            unevenFinishNum = unevenFinishNum + 1
            if unevenFinishNum >= unevenNum then
                if nil ~= unevenCallback then unevenCallback() end
            end
        end

        DelayCallMgr.DelayCall(OnSoldierUnevenFinished, duration, self.hero)

        local MAX_UNEVEN_DISTANCE = 25
        for _, soldier in pairs(self.soldiers) do
            if speed > soldier.moveSpeed then
                local unevenDisplacement = 
                    cc.pMul(cc.pNormalize(displacement), (speed - soldier.moveSpeed) / soldier.moveSpeed * MAX_UNEVEN_DISTANCE * math.random(0.5, 1))
                local move1 = wolf.DoMoveBy:Create(BattleHelper.GetDoActionDuration(duration / 5 * 3), cc.pMul(unevenDisplacement, -1))
                local move2 = wolf.DoMoveBy:Create(BattleHelper.GetDoActionDuration(duration / 5 * 3), unevenDisplacement)
                local sequence = wolf.DoSequence:Create(move1, move2)
                soldier:RunAction(sequence, {BattleConstants.WolfActionType.POS}, OnSoldierUnevenFinished, soldier, soldier.soldierIdx)
            else
                DelayCallMgr.DelayCall(OnSoldierUnevenFinished, duration, soldier)
            end
        end
    end
end

----------------------------------------------------

function DispTroopBase:Hurt(damage, crit, extraDamage, die, specialEffects, attackerPos, hittedParams, dieParams, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
    self.beingHittedNum = self.beingHittedNum + 1

    local hp = self.owner:GetData().hp
    if hp < 0 then hp = 0 end
    if true == die then hp = 0 end
    local numSoldierNew = math.ceil(hp / self.owner:GetData().hpMax * self.soldierNumMax)

    local hitOrDieNotFinishedCount = #self.soldiers + 1
    local function OnHitOrDieFinished(avatar)
        if avatar.dead then
            self:AvatarInFormation(avatar)

            if BattleConstants.AvatarType.SOLDIER == avatar.avatarType then
                avatar:Dispose()
            end
        end

        hitOrDieNotFinishedCount = hitOrDieNotFinishedCount - 1
        if hitOrDieNotFinishedCount <= 0 then
            self.beingHittedNum = self.beingHittedNum - 1

            if true == die then
                if 0 == self.beingHittedNum then
                    self.owner:Dispatch(BattleConstants.EventType.TROOP_DIE_FINISHED)
                else
                    self.waitingAllHitFinishToDie = true
                end
            
            else
                self.owner:Dispatch(BattleConstants.EventType.TROOP_BE_HITTED_FINISHED)

                if self.waitingAllHitFinishToDie and 0 == self.beingHittedNum then
                    self.waitingAllHitFinishToDie = false
                    self.owner:Dispatch(BattleConstants.EventType.TROOP_DIE_FINISHED)
                end
            end

            if nil ~= onAllActionsFinishedFunc then onAllActionsFinishedFunc() end
        end
    end

    local flag
    local soldier
    local soldierDiedIdxes = {}

    for i = #self.soldiers, numSoldierNew + 1, -1 do
        soldier = table.remove(self.soldiers, math.random(1, #self.soldiers))
        table.insert(soldierDiedIdxes, soldier.soldierIdx)

        self:AvatarOutOfFormation(soldier, false)

        self.owner:Dispatch(BattleConstants.EventType.SOLDIER_TO_DIE, soldier)

        flag = false
        for _, dieParam in pairs(dieParams) do
            if math.random() < dieParam.proportion then
                soldier:PlayDie(
                    attackerPos,
                    dieParam.animation, dieParam.params or {},
                    OnHitOrDieFinished, soldier)
                flag = true
                break
            end
        end
        if false == flag then
            soldier:PlayDie(
                attackerPos,
                BattleConstants.DieAnimation.NONE, {},
                OnHitOrDieFinished, soldier)
        end
    end

    self:ReFormation_(soldierDiedIdxes)

    for i = 1, #self.soldiers do
        soldier = self.soldiers[i]

        flag = false
        for _, hittedParam in pairs(hittedParams) do
            if math.random() < hittedParam.proportion then
                self.owner:Dispatch(BattleConstants.EventType.SOLDIER_TO_HITTED, soldier)
                soldier:PlayHitted(
                    attackerPos,
                    hittedParam.freezeDuration or 0,
                    hittedParam.animation, hittedParam.params or {},
                    OnHitOrDieFinished, soldier)
                flag = true
                break
            end
        end
        if false == flag then
            self.owner:Dispatch(BattleConstants.EventType.SOLDIER_TO_HITTED, soldier)
            soldier:PlayHitted(
                attackerPos,
                0,
                BattleConstants.HittedAnimation.NONE, {},
                OnHitOrDieFinished, soldier)
        end
    end

    ------------------------------------------------

    local function OnHeroActionFinished()
        if nil ~= onHeroActionFinishedFunc then onHeroActionFinishedFunc() end
        OnHitOrDieFinished(self.hero)
    end

    if true == die then
        self:AvatarOutOfFormation(self.hero, false)

        self.owner:Dispatch(BattleConstants.EventType.HERO_TO_DIE, self.hero)

        self.hero:PlayDie(
            attackerPos,
            BattleConstants.DieAnimation.BACK, {},
            OnHeroActionFinished)
    
    else
        self.owner:Dispatch(BattleConstants.EventType.HERO_TO_HITTED, self.hero)
        flag = false
        for _, hittedParam in pairs(hittedParams) do
            if math.random() < hittedParam.proportion then
                self.hero:PlayHitted(
                    attackerPos,
                    hittedParam.freezeDuration or 0,
                    hittedParam.animation, hittedParam.params or {},
                    OnHeroActionFinished)
                flag = true
                break
            end
        end
        if false == flag then
            self.hero:PlayHitted(
                attackerPos,
                0,
                BattleConstants.HittedAnimation.NONE, {},
                OnHeroActionFinished)
        end
    end
end

function DispTroopBase:Recover(recover, revive, callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    if true == revive then
        self.hero:SetPosSandbox(self:GetAvatarPosInFormation(self.hero))
        self.hero:SetHeight(0)

        self.owner:Dispatch(BattleConstants.EventType.HERO_TO_REVIVE, self.hero)

        table.insert(funcs, {function(callback)
            self.hero:PlayRevive(callback)
        end})
    end

    local hp = self.owner:GetData().hp
    if hp < 0 then hp = 0 end

    local numSoldierNew = math.ceil(hp / self.owner:GetData().hpMax * self.soldierNumMax)
    if numSoldierNew > self.soldierNumMax then
        numSoldierNew = self.soldierNumMax
    end

    for i = #self.soldiers + 1, numSoldierNew do
        local soldier = self:CreateSoldier_(i)
        soldier:SetAlpha(0)

        self.owner:Dispatch(BattleConstants.EventType.SOLDIER_TO_REVIVE, soldier)

        table.insert(funcs, {function(callback)
            DelayCallMgr.DelayCall(function()
                soldier:PlayRevive(callback)
            end, math.random() * 0.3)
        end})
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

---------------------------------------------------------

function DispTroopBase:HeroDialog(content, callback)
    self.hero:Dialog(content, callback)
end

function DispTroopBase:HeroShutUp()
    self.hero:ShutUp()
end

---------------------------------------------------------

function DispTroopBase:GetAvatarsOutOfFormation()
    return self.avatarsOutOfFormationAlready
end

function DispTroopBase:AvatarOutOfFormation(avatar, immediately)
    if false == table.indexof(self.avatarsOutOfFormationAlready, avatar) then 
        if false ~= immediately then
            self:DoPutAvatarOutOfFormation_(avatar)
            table.insert(self.avatarsOutOfFormationAlready, avatar)
            table.removebyvalue(self.avatarsOutOfFormationMarked, avatar)
    
        else
            if false == table.indexof(self.avatarsOutOfFormationMarked, avatar) then
                table.insert(self.avatarsOutOfFormationMarked, avatar)
            end
        end
    end
end

function DispTroopBase:AvatarInFormation(avatar)
    local idx = table.indexof(self.avatarsOutOfFormationAlready, avatar)
    if false ~= idx then
        self:DoPutAvatarInFormation_(avatar)
        table.remove(self.avatarsOutOfFormationAlready, idx)
    end
    table.removebyvalue(self.avatarsOutOfFormationMarked, avatar)
end

function DispTroopBase:IsAvatarInFormation(avatar, logic)
    if BattleConstants.AvatarType.HERO == avatar then
        if avatar ~= self.hero then return false end
    elseif BattleConstants.AvatarType.SOLDIER == avatar then
        if avatar ~= self.soldiers[avatar.soldierIdx] then return false end
    end
    
    if logic then
        return  false == table.indexof(self.avatarsOutOfFormationAlready, avatar) and
                false == table.indexof(self.avatarsOutOfFormationMarked, avatar)
    else
        return  false == table.indexof(self.avatarsOutOfFormationAlready, avatar)
    end
end

function DispTroopBase:DoPutMarkedAvatarsOutOfFormation_()
    for _, avatar in pairs(self.avatarsOutOfFormationMarked) do
        self:DoPutAvatarOutOfFormation_(avatar)
        table.insert(self.avatarsOutOfFormationAlready, avatar)
    end

    self.avatarsOutOfFormationMarked = {}
end

function DispTroopBase:DoPutAvatarOutOfFormation_(avatar)
    local pos = avatar:GetWorldPosSandbox()
    self.layerAvatars:RemoveChild(avatar)
    BattleStage.AddNodeToUnitLayer(avatar, true)
    avatar:SetWorldPosSandbox(pos)
    avatar:SetHeight(avatar:GetHeight() * self:GetScaleSandbox().x + self:GetWorldHeight())

    avatar.scalePerspectiveEnabled = BattleConfig.AVATAR_PERSPECTIVE_SCALE

    if avatar.darkValue ~= self.darkValue then
        avatar.darkValue = self.darkValue
        avatar.colorChanged = true
    end
end

function DispTroopBase:DoPutAvatarInFormation_(avatar)
    local pos = avatar:GetWorldPosSandbox()
    BattleStage.RemoveNodeFromUnitLayer(avatar, false)
    self.layerAvatars:AddChild(avatar)
    avatar:SetWorldPosSandbox(pos)
    avatar:SetHeight((avatar:GetHeight() - self:GetWorldHeight()) / self:GetScaleSandbox().x)

    avatar.scalePerspectiveEnabled = false

    if avatar.darkValue ~= 0 then
        avatar.darkValue = 0
        avatar.colorChanged = true
    end
end

---------------------------------------------------------

function DispTroopBase:GetAvatarPosInFormation(avatar, worldPos)
    local pos = nil
    if BattleConstants.AvatarType.HERO == avatar.avatarType then
        pos = self.formation[1]
    else
        pos = self.formation[avatar.soldierIdx + 1]
    end

    if worldPos or false ~= table.indexof(self.avatarsOutOfFormationAlready, avatar) then
        pos = self.nodeSandbox:PosLocal2World(pos)
    end

    return pos
end

function DispTroopBase:ReFormation_(freeSoldierIdx)
    if nil == next(freeSoldierIdx) or nil == next(self.soldiers) then return end

    table.sort(freeSoldierIdx)

    local i = 1
    local soldierToCoverPos
    local soldierIdxOld
    local soldierNum = #self.soldiers

    while freeSoldierIdx[i] and freeSoldierIdx[i] < self.soldiers[soldierNum].soldierIdx do
        soldierToCoverPos = self.soldiers[soldierNum]
        
        if self.formation[soldierToCoverPos.soldierIdx + 1].dist == self.formation[freeSoldierIdx[i] + 1].dist then
            break
        end
        soldierIdxOld = soldierToCoverPos.soldierIdx
        soldierToCoverPos.soldierIdx = freeSoldierIdx[i]
        self.owner:Dispatch(BattleConstants.EventType.SOLDIER_IDX_CHANGED, soldierToCoverPos, soldierIdxOld)
        table.insert(self.soldiers, freeSoldierIdx[i], table.remove(self.soldiers, soldierNum))
        i = i + 1
    end
end

return DispTroopBase