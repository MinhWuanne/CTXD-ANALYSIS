local PlayerTianDiTongShou = class("PlayerTianDiTongShou", BattleCls.CPlayerCommonSkill)

function PlayerTianDiTongShou:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerTianDiTongShou:OnSkillReleasing_(event)
    local eventName = event:GetData_object():GetEventName()

    if "CAST" == eventName then
        self:Cast_()
    elseif "RUN" == eventName then
        self:Run_()
    elseif "ARRIVE" == eventName then
        self:Arrive_()
    elseif "LEAVE_EXPLOSIVE_AND_BACK" == eventName then
        self:LeaveExplosive_()
        self:Back_()
    elseif "EXPLODE" == eventName then
        self:Explode_()
    else
        BattleCls.CPlayerCommonSkill.OnSkillReleasing_(self, event)
    end
end

function PlayerTianDiTongShou:Cast_()
    self.hero:PlayEffectsByConfig(self.skillInfo.cast, self.side, BattleConstants.TROOP_LOC_NONE)
end

function PlayerTianDiTongShou:Run_()
    self.hero:PlayEffectsByConfig(self.skillInfo.run, self.side, BattleConstants.TROOP_LOC_NONE)
    self.hero:MoveInSandbox(BattleHelper.GetPosByConfig(self.skillInfo.leaveExplosivePos, self.side, self.act.targetTroop), 0.5)
end

function PlayerTianDiTongShou:Arrive_()
    self.hero:StopMoveInSandbox()
    self.hero:SetPosSandbox(BattleHelper.GetPosByConfig(self.skillInfo.leaveExplosivePos, self.side, self.act.targetTroop))
    self.hero:PlayEffectsByConfig(self.skillInfo.arrive, self.side, BattleConstants.TROOP_LOC_NONE)
end

function PlayerTianDiTongShou:LeaveExplosive_()
    self.explosive = BattleHelper.CreateNodeByConfig(self.skillInfo.explosive, true, self.side, BattleConstants.TROOP_LOC_NONE)
    local leadingWire = BattleHelper.CreateNodeByConfig(self.skillInfo.leadingWire, true, self.side, BattleConstants.TROOP_LOC_NONE)
    self.explosive:AddChild(leadingWire)

    local pos = self.hero:GetPosSandbox()
    if BattleConstants.Side.ATT == self.side then
        pos.y = pos.y + 75
    else
        pos.y = pos.y - 75
    end
    self.explosive:SetPosSandbox(pos)
    BattleStage.AddNodeToUnitLayer(self.explosive, true)
end

function PlayerTianDiTongShou:Back_()
    self.hero:MoveInSandbox(self.troopDisplay:GetAvatarPosInFormation(self.hero), 2)
end

function PlayerTianDiTongShou:Explode_()
    local explosion = BattleHelper.CreateNodeByConfig(self.skillInfo.explosion, false, self.side, BattleConstants.TROOP_LOC_NONE)
    local explosionPos = self.explosive:GetPosSandbox()
    explosion:SetPosSandbox(explosionPos)
    BattleStage.AddNodeToSky(explosion, true)
    
    self.skillInfo.attackerPosAbsolute = cc.p(explosionPos.x, explosionPos.y)

    BattleHelper.PlayNodeCreatedByConfig(explosion, nil, nil, function()
        BattleStage.RemoveNodeFromSky(explosion, true)
        explosion = nil
    end)
    
    BattleStage.RemoveNodeFromUnitLayer(self.explosive, true)
    self.explosive = nil

    BattleStage.ShakeScreen(BattleConstants.ShakeScreenAmplitude.STRONG)
    
    self:RunHitEnemiesBySkillInfo_()

    local showTextNodeOnHero = self.troopDisplay.showTextNodeOnHero
    self.troopDisplay.showTextNodeOnHero = true
    self:HurtMyself_()
    self.troopDisplay.showTextNodeOnHero = showTextNodeOnHero

    self.hero:MoveInSandbox(self.troopDisplay:GetAvatarPosInFormation(self.hero), 0.35)
    self.hero:Jump(100, 0.35)
end

return PlayerTianDiTongShou