local PlayerBaiYiDuJiang = class("PlayerBaiYiDuJiang", BattleCls.CPlayerCommonSkill)

function PlayerBaiYiDuJiang:InitStepConditions_()
    BattleCls.CPlayerCommonSkill.InitStepConditions_(self)

    self.stepConditions["ship_cast_over"] = false
end

function PlayerBaiYiDuJiang:OnInfoEvent_(eventName, params, callback)
    if "ship_cast" == eventName then
        self:ShowShipCast_(callback)
    elseif "hero_board" == eventName then
        self:Board_(callback)
    elseif "ship_att" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            self:ShowShipAtt_(callback)
        end, {"ship_cast_over"})
    elseif "hero_back" == eventName then
        self:Back_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerBaiYiDuJiang:ShowShipCast_(callback)
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(self.skillInfo.ship.file)
    node:SetDragonBones(self.skillInfo.ship.res)
    node:Stop()

    local scale = 1 / (ResScaleTable[self.skillInfo.ship.file] or 1)
    node:SetLocalScale(cc.p(scale, scale))
    
    self.ship = BattleCls.CStageEffectDisplay.new()
    self.ship:Init(node)

    BattleStage.AddStageEffect(self.ship, 1)
    self.ship:GetNode():SetWorldPos(cc.p(wolf.SystemData:GetScreenW(), 0))

    self.ship:GetNode():AddEventLua(Evt.Evt_Core_DB_COMPLETE, function()
        self.ship:GetNode():Hide()

        self.stepConditions["ship_cast_over"] = true

        if nil ~= callback then callback() end
    end)
    self.ship:GetNode():Play()
end

function PlayerBaiYiDuJiang:ShowShipAtt_(callback)
    self.ship:GetNode():Show()

    self.ship:GetNode():AddEventLua(Evt.Evt_Core_DB_COMPLETE, function()
        BattleStage.RemoveStageEffect(self.ship, true)
        self.ship = nil

        if nil ~= callback then callback() end
    end)
    self.ship:GetNode():Play()
end

function PlayerBaiYiDuJiang:Board_(callback)
    local avatarNum = 1 + #self.troopDisplay:GetSoldiers()
    local avatarFadedNum = 0
    local function OnFadedOut()
        avatarFadedNum = avatarFadedNum + 1
        if nil ~= callback and avatarFadedNum >= avatarNum then
            callback()
        end
    end

    local function FadeOutAvatar(avatar, callback)
        avatar:FadeOut(0.1, callback)
--        avatar:ChangeHeight(120, 0.1, nil, nil, callback)
    end

    FadeOutAvatar(self.hero, OnFadedOut)
    for _, soldier in pairs(self.troopDisplay:GetSoldiers()) do
        DelayCallMgr.DelayCall(FadeOutAvatar, math.random() * 0.3, soldier, OnFadedOut)
    end
end

function PlayerBaiYiDuJiang:Back_(callback)
    if self.hero.dead then
        if nil ~= callback then callback() end
        return
    end

    local avatarNum = 1 + #self.troopDisplay:GetSoldiers()
    local avatarFadedNum = 0
    local function OnFadedIn()
        avatarFadedNum = avatarFadedNum + 1
        if nil ~= callback and avatarFadedNum >= avatarNum then
            callback()
        end
    end

    local function FadeInAvatar(avatar, callback)
        avatar:FadeIn(0.1, callback)
--        avatar:ChangeHeight(0, 0.1, nil, nil, callback)
    end

    FadeInAvatar(self.hero, OnFadedIn)
    for _, soldier in pairs(self.troopDisplay:GetSoldiers()) do
        DelayCallMgr.DelayCall(FadeInAvatar, math.random() * 0.3, soldier, OnFadedIn)
    end
end

return PlayerBaiYiDuJiang