local PlayerLieHuoLiuXing = class("PlayerLieHuoLiuXing", BattleCls.CPlayerCommonSkill)

function PlayerLieHuoLiuXing:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerLieHuoLiuXing:OnInfoEvent_(eventName, params, callback)
    if "SHOOT" == eventName then
        self:Shoot_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerLieHuoLiuXing:Shoot_(callback)
    local attackFinishedNum = 0
    local function OnHitted(loc)
        self:PlayHittedEffectsForTroop_(loc)
        self:RunChildActsOfTroop_(loc)

        attackFinishedNum = attackFinishedNum + 1
        if attackFinishedNum == #self.enemyLocs then
            if nil ~= callback then callback() end
        end
    end

    local rock, targetTroop
    for _, loc in pairs(self.enemyLocs) do
        rock = BattleCls.CEffRock.new()
        rock:Init()

        targetTroop = BattleMgrCur.troopMgr:GetTroopEntityByLoc(loc)

        rock:Fly(self.hero:GetWorldPosSandbox(), 100, targetTroop:GetDisplay():GetWorldPosSandbox(), 30, function()
            OnHitted(loc)
        end)
    end
end

return PlayerLieHuoLiuXing