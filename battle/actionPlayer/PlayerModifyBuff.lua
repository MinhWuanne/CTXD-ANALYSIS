local PlayerModifyBuff = class("PlayerModifyBuff", BattleCls.CPlayerBase)

function PlayerModifyBuff:Run(act, srcAct)
    assert(iskindof(act, "ActModifyBuff"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerModifyBuff:DoRun_(srcAct)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)

    local buff = troopEntity:GetData():GetBuff(self.act.uId)

    if nil == buff then
        self:FinishAct_()
        return
    end

    local buffCmdsModified = buff:ModifyByServer(self.act.buff)

    local funcChain = FuncChainMgr.GetFuncChain()
    
    for _, buffCmd in pairs(buffCmdsModified) do
        funcChain:PushFunc(function(callback)
            if nil ~= buffCmd.player then
                buffCmd.player:PlayModified(function()
                    self:HandleModifyBuffCmd_(buffCmd)
                    if nil ~= callback then callback() end
                end)
            
            else
                self:HandleModifyBuffCmd_(buffCmd)
                if nil ~= callback then callback() end
            end
        end)
    end

    funcChain:Run(function()
        self:RunLeftChildActs_(BattleConstants.PlayActSequence.STEP)
        self:WaitAllChildActFinishedAndFinishSelf_()
    end)
end

function PlayerModifyBuff:HandleModifyBuffCmd_(buffCmd)
    if BattleConstants.BuffCmdType.STATUS == buffCmd.type and BattleConstants.BuffCmdStatusType.EVOLVATION == buffCmd.status then
        self:PlayChildActs_(self.act:SearchActChildren(function(act)
            return  self.act.srcTroop == act.srcTroop and
                    (   BattleConstants.ActType.REMOVE_BUFF == act.type or
                        BattleConstants.ActType.RECOVER == act.type or
                        BattleConstants.ActType.MODIFY_HP_MAX == act.type
                    ) and
                    false == act.started
        end))
    
    elseif BattleConstants.BuffCmdType.STATUS == buffCmd.type and BattleConstants.BuffCmdStatusType.SHIELDER_FALCHION == buffCmd.status then
        self:PlayChildActs_(self.act:SearchActChildren(function(act)
            return  self.act.srcTroop == act.srcTroop and
                    BattleConstants.ActType.REMOVE_BUFF == act.type and
                    false == act.started
        end))
    end
end

return PlayerModifyBuff