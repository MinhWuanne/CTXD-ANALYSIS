local EntityChariotTroop = class("EntityChariotTroop", BattleCls.CEntityTroop)

function EntityChariotTroop:Init(troop)
    BattleCls.CEntityTroop.Init(self, troop, BattleCls.CDispChariotTroop)
    self.moveSpeed = 300
end

function EntityChariotTroop:InitUI_()
    BattleCls.CEntityTroop.InitUI_(self)

    self.ui:SetHeight(BattleConfig.GetChariotHeight(self.owner:GetData().type) + BattleConfig.Troop.CHARIOT_HEIGHT + 70)
end

function EntityChariotTroop:InitSensor_()
    BattleCls.CEntityTroop.InitSensor_(self)

    self.seneor:SetHeight(BattleConfig.GetChariotHeight(self.owner:GetData().type))
end

function EntityChariotTroop:Die(damage, crit, extraDamage, specialEffects, attackerPos, dieParams, realDie, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
    self.display:FadeOut(0.8, function()
        if nil ~= onHeroActionFinishedFunc then onHeroActionFinishedFunc() end
        if nil ~= onAllActionsFinishedFunc then onAllActionsFinishedFunc() end
    end)
end

function EntityChariotTroop:MoveForwardWhenSectionBye(callback)
    self.display:FadeOut(0.8, callback)
end

function EntityChariotTroop:FightDecisiveBattle(hpLeft, callback)
    self.display:FadeOut(0.8, callback)
end

function EntityChariotTroop:CreateSeparation()
    local separation = BattleCls.CDispChariotTroop.new()
    separation:Init(self)

    if separation.flying then
        BattleStage.AddNodeToSky(separation, true)
    else
        BattleStage.AddNodeToUnitLayer(separation, true)
    end

    separation:AvatarOutOfFormation(separation:GetHero(), true)

    return separation
end

function EntityChariotTroop:DisposeSeparation(separation)
    if separation.flying then
        BattleStage.RemoveNodeFromSky(separation, true)
    else
        BattleStage.RemoveNodeFromUnitLayer(separation, true)
    end
end

return EntityChariotTroop