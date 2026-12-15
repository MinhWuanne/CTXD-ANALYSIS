local PlayerUltSkillEnd = class("PlayerUltSkillEnd", BattleCls.CPlayerBase)

function PlayerUltSkillEnd:Run(act, srcAct)
    assert(iskindof(act, "ActUltSkillEnd"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerUltSkillEnd:DoRun_(srcAct)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)

    troopEntity:QuitUltimateSkillCasting(self.act.interrupted, function()
        self:FinishAct_()
    end)
end

return PlayerUltSkillEnd