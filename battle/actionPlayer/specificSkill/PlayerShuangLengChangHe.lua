local PlayerShuangLengChangHe = class("PlayerShuangLengChangHe", BattleCls.CPlayerCommonSkill)

function PlayerShuangLengChangHe:InitStepConditions_()
    BattleCls.CPlayerCommonSkill.InitStepConditions_(self)

    self.stepConditions["shoot_over"] = false
end

function PlayerShuangLengChangHe:OnInfoEvent_(eventName, params, callback)
    if "SHOOT" == eventName then
        self:Shoot_(function()
            self.stepConditions["shoot_over"] = true
        end, callback)
    
    elseif "BREAK" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            self:Break_(callback)
        end, {"shoot_over"})
    
    elseif "BACK" == eventName then
         self:Back_(callback)
    
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerShuangLengChangHe:Shoot_(onHittedFunc, callback)
    local function OnHitted()
        self:RunSpecificHitForHitPlayersOfRunning_("hitted1", callback)
        if nil ~= onHittedFunc then onHittedFunc() end
    end
    
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(self.skillInfo.bullet.file)
    node:SetDragonBones(self.skillInfo.bullet.res)

    local bullet = BattleCls.CEffLine.new()
    bullet:Init(node, 3000, true)

    bullet:Fly(self.hero:GetWorldPosSandbox(), 120, self.targetTroopDisplay:GetWorldPosSandbox(), 80, OnHitted)
end

function PlayerShuangLengChangHe:Break_(callback)
    local ice = self.targetTroopDisplay.layerUpper:GetChildByName("ice")
    self.targetTroopDisplay:RemoveBoundEffectFromUpper(ice, true)

    self:RunSpecificHitForHitPlayersOfRunning_("hitted2", callback)
end

function PlayerShuangLengChangHe:Back_(callback)
    self.hero:PlayMove_(self.troopDisplay:GetAvatarPosInFormation(self.hero), 0.2, nil, nil, false, false, callback)
end

return PlayerShuangLengChangHe