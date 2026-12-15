local PlayerAddBuff = class("PlayerAddBuff", BattleCls.CPlayerBase)

function PlayerAddBuff:Run(act, srcAct, ...)
    assert(iskindof(act, "ActAddBuff"))

    BattleCls.CPlayerBase.Run(self, act, srcAct, ...)
end

function PlayerAddBuff:DoRun_(srcAct, ...)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)

    local function OnAllBuffCmdsFinished()
        self:RunLeftChildActs_(BattleConstants.PlayActSequence.STEP)
        self:WaitAllChildActFinishedAndFinishSelf_()
    end

    local args = {...}
    local function OnBuffCmdStarted(buffCmd)
        self:HandleAddBuffCmd_(buffCmd, unpack(args))

        if  true == troopEntity:GetData().casting and
            (BattleConstants.BuffCmdStatusType.STUN == buffCmd.status or
            BattleConstants.BuffCmdStatusType.SILENT == buffCmd.status or
            BattleConstants.BuffCmdStatusType.CHAOS == buffCmd.status)
        then
            troopEntity:QuitUltimateSkillCasting(true)
        end
    end

    local buffCmdsPlayFinishedNum = 0
    local function OnBuffCmdFinished(buffCmd)
        buffCmdsPlayFinishedNum = buffCmdsPlayFinishedNum + 1
        if buffCmdsPlayFinishedNum == #self.act.buff.buffCmds then
            OnAllBuffCmdsFinished()
        end
    end

    if false == troopEntity:AddBuff(self.act.buff, OnBuffCmdStarted, OnBuffCmdFinished) then
        OnAllBuffCmdsFinished()
    
    else
        self:HandleAddBuff_(self.act.buff)

        if nil == next(self.act.buff.buffCmds) then
            OnAllBuffCmdsFinished()
        end
    end
end

function PlayerAddBuff:HandleAddBuff_(buff)
    if  BattleConstants.BuffId.QIAO_SHAN_ZHEN_HU_EVOLVATION_3 == buff.id or
        BattleConstants.BuffId.QIAO_SHAN_ZHEN_HU_EVOLVATION_3_AWAKE == buff.id
    then
        self:PlayChildActs_(self.act:SearchActChildren(function(act)
            return BattleConstants.ActType.MODIFY_BUFF == act.type and false == act.started
        end))
    end
end

function PlayerAddBuff:HandleAddBuffCmd_(buffCmd, ...)
    if BattleConstants.BuffCmdType.ATTR == buffCmd.type then
        if  BattleConstants.BuffCmdAttrType.HP_INCREASE == buffCmd.attr
        then
            self:PlayChildActs_(self.act:SearchActChildren(function(act)
                return  self.act.srcTroop == act.srcTroop and
                        BattleConstants.ActType.RECOVER == act.type and
                        false == act.started
            end), nil, ...)
    
        elseif  BattleConstants.BuffCmdAttrType.HP_DECREASE == buffCmd.attr
        then
            self:PlayChildActs_(self.act:SearchActChildren(function(act)
                return  self.act.srcTroop == act.srcTroop and
                        BattleConstants.ActType.HURT == act.type and
                        false == act.started
            end), nil, ...)
    
        elseif  BattleConstants.BuffCmdAttrType.SP_INCREASE == buffCmd.attr
        then
            self:PlayChildActs_(self.act:SearchActChildren(function(act)
                return
                    (self.act.srcTroop == act.srcTroop and BattleConstants.ActType.SP == act.type and act.deltaSP >= 0 and false == act.started) or
                    (self.act.srcTroop == act.srcTroop and BattleConstants.ActType.ULTIMATE_SKILL_READY == act.type and false == act.started)
            end), nil, ...)
    
        elseif  BattleConstants.BuffCmdAttrType.SP_DECREASE == buffCmd.attr
        then
            self:PlayChildActs_(self.act:SearchActChildren(function(act)
                return
                    (self.act.srcTroop == act.srcTroop and BattleConstants.ActType.SP == act.type and act.deltaSP <= 0 and false == act.started) or
                    (self.act.srcTroop == act.srcTroop and BattleConstants.ActType.ULITMATE_SKILL_END == act.type and false == act.started)
            end), nil, ...)
        end
    
    elseif BattleConstants.BuffCmdType.STATUS == buffCmd.type then
        if  BattleConstants.BuffCmdStatusType.STUN == buffCmd.status or
            BattleConstants.BuffCmdStatusType.SILENT == buffCmd.status or
            BattleConstants.BuffCmdStatusType.CHAOS == buffCmd.status or
            BattleConstants.BuffCmdStatusType.DISAPPEARED == buffCmd.status
        then
            self:PlayChildActs_(self.act:SearchActChildren(function(act)
                return  self.act.srcTroop == act.srcTroop and
                        BattleConstants.ActType.ULITMATE_SKILL_END == act.type and
                        false == act.started
            end), nil, ...)
        
        elseif  BattleConstants.BuffCmdStatusType.EVOLVATION == buffCmd.status
        then
            self:PlayChildActs_(self.act:SearchActChildren(function(act)
                return  self.act.srcTroop == act.srcTroop and
                        (   BattleConstants.ActType.REMOVE_BUFF == act.type or
                            BattleConstants.ActType.RECOVER == act.type or
                            BattleConstants.ActType.MODIFY_HP_MAX == act.type or
                            BattleConstants.ActType.EIGHT_DIAGRAMS == act.type
                        ) and
                        false == act.started
            end), nil, ...)
            
        elseif  BattleConstants.BuffCmdStatusType.BURNING == buffCmd.status or
                BattleConstants.BuffCmdStatusType.BLEEDING == buffCmd.status
        then
            self:PlayChildActs_(self.act:SearchActChildren(function(act)
                return  self.act.srcTroop == act.srcTroop and
                        BattleConstants.ActType.HURT == act.type and
                        false == act.started
            end), nil, ...)

        elseif  BattleConstants.BuffCmdStatusType.SHIFT_LOC == buffCmd.status
        then
            self:PlayChildActs_(self.act:SearchActChildren(function(act)
                return  self.act.srcTroop == act.srcTroop and
                        BattleConstants.ActType.SHIFT_LOC == act.type and
                        false == act.started
            end), nil, ...)
        end
    end

    if buffCmd.stolen then
        self:PlayChildActs_(self.act:SearchActChildren(function(act)
            return  self.act.srcTroop == act.srcTroop and
            BattleConstants.ActType.STOLEN == act.type and
            buffCmd.attrName == act.attrName and
            false == act.started
        end, nil, ...))
    end

    return results
end

return PlayerAddBuff