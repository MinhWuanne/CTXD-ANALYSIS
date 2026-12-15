local PlayerUltSkillReady = class("PlayerUltSkillReady", BattleCls.CPlayerBase)

function PlayerUltSkillReady:Run(act, srcAct)
    assert(iskindof(act, "ActUltSkillReady"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerUltSkillReady:DoRun_(srcAct)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)

    troopEntity:PreLoadSkillRes()

    troopEntity:EnterUltimateSkillCasting(function()
        self:FinishAct_()
    end)
end

return PlayerUltSkillReady