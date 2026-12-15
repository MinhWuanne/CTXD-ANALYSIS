local PlayeYanQiXiGu = class("PlayeYanQiXiGu", BattleCls.CPlayerCommonSkill)

function PlayeYanQiXiGu:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false
    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayeYanQiXiGu:OnInfoEvent_(eventName, params, callback)
    if "showBuff" == eventName then 
        -- self:ShowBuff(self.skillInfo.light,callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayeYanQiXiGu:ShowBuff(info, callback)
    local troops = BattleMgrCur.GetTroopMgr():GetTroopEntitysBySide(self.troopEntity:GetSide())
    local firend_locs = {}
    for i=1,#troops do
        local troop = troops[i]
        firend_locs[#firend_locs + 1] = troop:GetLoc()
    end
    self.troopEntity:GetDisplay():RunSkillConfig_(info, firend_locs, callback)
end

function PlayeYanQiXiGu:ShootOneArrow_(actGroupIdx)
    local actGroup = self.actGroupsOfHit[actGroupIdx]

    local arrow = BattleCls.CEffBlueArrow.new()
    arrow:Init()
    
    local targetTroop = BattleMgrCur.troopMgr:GetTroopEntityByLoc(actGroup.actBatches[1].srcTroop)
    arrow:Fly(
        self.hero:GetWorldPosSandbox(), 100,
        cc.pAdd(targetTroop:GetDisplay():GetWorldPosSandbox(), cc.p(math.random(-50, 50), math.random(-50, 50))), BattleConfig.Troop.TROOP_HEIGHT + 40,
        function()
            self:PlayActGroupOfOneTroop_(actGroup)
        end)
end

return PlayeYanQiXiGu
