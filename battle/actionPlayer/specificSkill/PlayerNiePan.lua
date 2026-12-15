local PlayerNiePan = class("PlayerNiePan", BattleCls.CPlayerCommonSkill)

function PlayerNiePan:Skill_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    local modalShowed = BattleStage.modalShowed
    if false == modalShowed then
        funcChain:PushFunc(BattleStage.ShowModal, {self.act.srcTroop})
    end

    funcChain:PushFunc(BattleCls.CPlayerCommonSkill.Skill_, self)

    if false == modalShowed then
        funcChain:PushFunc(BattleStage.HideModal)
    end
    
    funcChain:Run(callback)
end

function PlayerNiePan:OnInfoEvent_(eventName, params, callback)
    if "REVIVE" == eventName then
        local actRevive = nil
        for _, act in pairs(self.act.childActs) do
            if BattleConstants.ActType.RECOVER == act.type and self.act.srcTroop == act.srcTroop then
                actRevive = act
                break
            end
        end
        
        assert(nil ~= actRevive)
        if nil ~= callback then
            actRevive:AddEventListener(BattleConstants.EventType.ACT_FINISHED, callback)
        end
        self:PlayChildAct_(actRevive, true)
    
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end   
end

return PlayerNiePan