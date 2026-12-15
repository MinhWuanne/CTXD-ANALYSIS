local PlayerSPSeal = class("PlayerSPSeal", BattleCls.CPlayerBase)

function PlayerSPSeal:Run(act, srcAct)
    assert(iskindof(act, "ActSPSeal"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerSPSeal:DoRun_(srcAct)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)

    local isReturnSP = false
    local actSP = self.act:SearchActChildren(function(act)
        return  BattleConstants.ActType.SP == act.type and
                not act.started
    end)[1]
    if self.act.deltaSP == - BattleConstants.SP_SEAL_MAX and actSP.srcTroop ~= self.act.srcTroop then
        isReturnSP = true
    end

    local function PlaySP()
        self:PlayChildActs_({actSP}, function()
            self:RunLeftChildActs_(BattleConstants.TroopSequence.SYNC)
            self:WaitAllChildActFinishedAndFinishSelf_()
        end)
    end

    local sealBuff = troopEntity:GetData():GetBuff(self.act.sealBuffUId)
    local sealPlayer
    if nil ~= sealBuff then
        for _, buffCmd in pairs(sealBuff.buffCmds) do
            if BattleConstants.BuffCmdType.STATUS == buffCmd.type and BattleConstants.BuffCmdStatusType.SEAL == buffCmd.status then
                buffCmd:ChangeSP(self.act.deltaSP)

                if nil ~= buffCmd.player then
                    sealPlayer = buffCmd.player
                end

                break
            end
        end
    end

    if nil ~= sealPlayer then
        if isReturnSP then
            BattleStage.AddTroopUpModal(actSP.srcTroop)
            sealPlayer:ReturnSP(BattleMgrCur.troopMgr:GetTroopEntityByLoc(actSP.srcTroop), PlaySP)
        else
            PlaySP()
            sealPlayer:StealSP()
        end
    
    else
        PlaySP()
    end
end

return PlayerSPSeal