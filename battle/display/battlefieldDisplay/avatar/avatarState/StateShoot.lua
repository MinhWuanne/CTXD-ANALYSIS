local StateShoot = class("StateShoot", BattleCls.CAvatarStateBase)

function StateShoot:Enter(avatar, shotType, shotParams, targetWorldPosSandbox, targetHeight, fromHeight, onShootingFunc, onShootFinishedFunc, onHittingFunc)
    self.super.Enter(self, avatar)

    avatar.stateShootInfo = {}
    avatar.stateShootInfo.shot = false
    avatar.stateShootInfo.finished = false
    avatar.stateShootInfo.shotType = shotType
    avatar.stateShootInfo.shotParams = shotParams or {}
    avatar.stateShootInfo.targetWorldPosSandbox = targetWorldPosSandbox
    avatar.stateShootInfo.targetHeight = targetHeight
    avatar.stateShootInfo.fromHeight = fromHeight
    avatar.stateShootInfo.onShootingFunc = onShootingFunc
    avatar.stateShootInfo.onShootFinishedFunc = onShootFinishedFunc
    avatar.stateShootInfo.onHittingFunc = onHittingFunc

    local function OnShooting()
        avatar.stateShootInfo.shot = true
        
        self:DoShot_(avatar, avatar.stateShootInfo)

        if nil ~= onShootingFunc then onShootingFunc() end
    end

    local function OnShootFinished()
        avatar.stateShootInfo.finished = true

        avatar:PlayIdle()

        if nil ~= onShootFinishedFunc then onShootFinishedFunc() end
    end

    local effects = SkillEffectTable.rangeAttack[shotType] or {}
    avatar:PlayEffectsByConfig(effects, avatar:GetSide(), BattleConstants.TROOP_LOC_NONE)

    avatar:PlayAction_(BattleConstants.AvatarActionType.ATTACK, OnShooting, OnShootFinished)
end

function StateShoot:Exit(avatar)
    avatar:StopAction_()

    local stateShootInfo = avatar.stateShootInfo
    avatar.stateShootInfo = {}

    if false == stateShootInfo.shot and false == stateShootInfo.finished then
        self:DoShot_(avatar, stateShootInfo)

        if nil ~= stateShootInfo.onShootingFunc then
--            avatar.stateMachine:SetStateChangedFuncWithParams(stateShootInfo.onShootingFunc)
            stateShootInfo.onShootingFunc()
        end
    end

    if false == stateShootInfo.finished then
        if nil ~= stateShootInfo.onShootFinishedFunc then
            stateShootInfo.onShootFinishedFunc()
        end
    end

    self.super.Exit(self, avatar)
end

function StateShoot:OnTelegram(avatar, msg, ...)
    self.super.OnTelegram(self, avatar, msg, ...)
end

--------------------------------------------------------

function StateShoot:Skip(avatar, shotType, targetWorldPosSandbox, targetHeight, fromHeight, onShootingFunc, onShootFinishedFunc, onHittingFunc)
    if nil ~= onShootingFunc then onShootingFunc() end
    if nil ~= onShootFinishedFunc then onShootFinishedFunc() end

    local stateShootInfo = {}
    stateShootInfo.onHittingFunc = stateShootInfo.onHittingFunc
    stateShootInfo.targetWorldPosSandbox = stateShootInfo.targetWorldPosSandbox
    self:DoShot_(avatar, stateShootInfo)
end

--------------------------------------------------------

function StateShoot:DoShot_(avatar, stateShootInfo)
    local arrow
    if BattleConstants.ShotType.ARROW == stateShootInfo.shotType then
        arrow = BattleCls.CEffArrow.new()
    elseif BattleConstants.ShotType.ROCK == stateShootInfo.shotType then
        arrow = BattleCls.CEffRock.new()
    elseif BattleConstants.ShotType.HUGE_ARROW == stateShootInfo.shotType then
        arrow = BattleCls.CEffHugeArrow.new()
    elseif BattleConstants.ShotType.FIREBALL == stateShootInfo.shotType then
        arrow = BattleCls.CEffFireball.new()
    elseif BattleConstants.ShotType.FLY_WHEEL == stateShootInfo.shotType then
        arrow = BattleCls.CEffFlyWheel.new()
    elseif BattleConstants.ShotType.BLUE_ARROW == stateShootInfo.shotType then
        arrow = BattleCls.CEffBlueArrow.new()
    end

    assert(nil ~= arrow)

    arrow:Init(unpack(avatar.stateShootInfo.shotParams))

    local function OnHitting()
        if nil ~= stateShootInfo.onHittingFunc then
            stateShootInfo.onHittingFunc()
        end
    end

    local fromWorldPosSandbox = avatar:GetWorldPosSandbox(cc.p(0, 0), "")

    arrow:Fly(fromWorldPosSandbox, stateShootInfo.fromHeight or 30, stateShootInfo.targetWorldPosSandbox, stateShootInfo.targetHeight or 30, OnHitting)
end

return StateShoot