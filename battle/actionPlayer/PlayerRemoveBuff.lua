local PlayerRemoveBuff = class("PlayerRemoveBuff", BattleCls.CPlayerBase)

function PlayerRemoveBuff:Run(act, srcAct)
    assert(iskindof(act, "ActRemoveBuff"))

    BattleCls.CPlayerBase.Run(self, act, srcAct)
end

function PlayerRemoveBuff:DoRun_(srcAct)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)

    local buff = troopEntity:GetData():GetBuff(self.act.uId)

    if nil == buff then
        self:FinishAct_()
        return
    end

    self:HandleRemoveBuff_(buff)

    for _, buffCmd in pairs(buff.buffCmds) do
        self:HandleRemoveBuffCmd_(buffCmd)
    end

    troopEntity:RemoveBuff(self.act.uId, function()
        self:RunLeftChildActs_(BattleConstants.PlayActSequence.STEP)
        self:WaitAllChildActFinishedAndFinishSelf_()
    end)
end

function PlayerRemoveBuff:HandleRemoveBuff_(buff)
    if  BattleConstants.BuffId.QIAO_SHAN_ZHEN_HU_EVOLVATION_3 == buff.id or
        BattleConstants.BuffId.QIAO_SHAN_ZHEN_HU_EVOLVATION_3_AWAKE == buff.id
    then
        self:PlayChildActs_(self.act:SearchActChildren(function(act)
            return BattleConstants.ActType.MODIFY_BUFF == act.type and false == act.started
        end))
    end
end

function PlayerRemoveBuff:HandleRemoveBuffCmd_(buffCmd)
    if buffCmd:Break() then
        local function RunBreak(hitInfo)
            self.skillInfo = hitInfo

            local hitDelay = self.skillInfo.hitDelay or {0}
            local hitSequence = self.skillInfo.hitSequence or BattleConstants.TroopSequence.SYNC

            for _, act in pairs(self.act:SearchActChildren(function(act)
                return (BattleConstants.ActType.HURT == act.type or BattleConstants.ActType.DODGE == act.type or BattleConstants.ActType.EVADE == act.type) and false == act.started
            end)) do
                DelayCallMgr.DelayCall(function()
                    local troopEntitySplashed = BattleMgrCur.troopMgr:GetTroopEntityByLoc(act.srcTroop)
                    troopEntitySplashed:PlayHittedBySkill(self.skillInfo.hitEffects or {}, self.act.srcTroop)
                    DelayCallMgr.DelayCall(function()
                        self:PlayChildAct_(act)
                    end, self.skillInfo.hitActDelaySinceEffect or 0)
                end, BattleHelper.GetDelayForTroop(act.srcTroop, hitDelay, hitSequence))
            end
        end

        --resReady是必须加的,否者可能OnBreaking执行完后,player在troop的removebuff时候就把player清空了
        if nil ~= buffCmd.player and buffCmd.player.resReady then
            buffCmd.player:OnBreaking(function()
                RunBreak(nil ~= buffCmd.player.GetBreakHitInfo and buffCmd.player:GetBreakHitInfo() or {})
            end)
        else
            RunBreak({})
        end

        return
    end

    if BattleConstants.BuffCmdType.STATUS == buffCmd.type and BattleConstants.BuffCmdStatusType.SHIFT_LOC == buffCmd.status then
        self:PlayChildActs_(self.act:SearchActChildren(function(act)
            return BattleConstants.ActType.SHIFT_LOC == act.type and false == act.started
        end))

        return
    end

    if BattleConstants.BuffCmdType.STATUS == buffCmd.type and BattleConstants.BuffCmdStatusType.EVOLVATION == buffCmd.status then
        self:PlayChildActs_(self.act:SearchActChildren(function(act)
            return BattleConstants.ActType.MODIFY_HP_MAX == act.type and false == act.started
        end))

        return
    end
end

return PlayerRemoveBuff