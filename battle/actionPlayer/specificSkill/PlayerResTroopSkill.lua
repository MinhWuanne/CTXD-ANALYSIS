local PlayerResTroopSkill = class("PlayerResTroopSkill", BattleCls.CPlayerCommonSkill)

function PlayerResTroopSkill:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerResTroopSkill:InitStepConditions_()
    BattleCls.CPlayerCommonSkill.InitStepConditions_(self)

    self.stepConditions["attack_over"] = false
end

function PlayerResTroopSkill:OnInfoEvent_(eventName, params, callback)
    if "ATTACK" == eventName then
        self:Attack_(function()
            self.stepConditions["attack_over"] = true
            if nil ~= callback then callback() end
        end)
    
    elseif "GO_BACK" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            if not self.troopEntity:GetData().dead then
                self.troopEntity:GoBack(callback)
            else
                if nil ~= callback then callback() end
            end
        end, {"attack_over"})
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerResTroopSkill:Attack_(callback)
    self.troopEntity:MoveInSandbox(BattleHelper.GetPosByConfig(self.skillInfo.chargePos, self.side), -2, nil, nil, true, function()
        self.troopDisplay:CloseAttack(function()
            self.troopDisplay:PlayEffectsByConfig(self.skillInfo.dirt, self.side, BattleConstants.TROOP_LOC_NONE)

            self:RunHitEnemiesBySkillInfo_(callback)
        end, callback)
    end)
end

return PlayerResTroopSkill