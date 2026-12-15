local PlayerFengHouBaZhen = class("PlayerFengHouBaZhen", BattleCls.CPlayerCommonSkill)

function PlayerFengHouBaZhen:DoRun_()
    self.autoRunBuffFriendsBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerFengHouBaZhen:OnInfoEvent_(eventName, params, callback)
    if "CAST_EIGHT_DIAGRAMS_SKILLS" == eventName then
        self:CastEightDiagramsSkills_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerFengHouBaZhen:CastEightDiagramsSkills_(callback)
    local function IsEightDiagramsSkillAct(act)
        return BattleConstants.ActType.EIGHT_DIAGRAMS == act.type and
            act.srcTroop == self.act.srcTroop and not act.started
    end

    local eightDiagramsSkillActs = self.act:SearchActChildren(IsEightDiagramsSkillAct)

    if 1 == #eightDiagramsSkillActs then
        eightDiagramsSkillActs[1].showPrepare = true
        eightDiagramsSkillActs[1].showFinish = true
    elseif 2 == #eightDiagramsSkillActs then
        eightDiagramsSkillActs[1].showPrepare = true
        eightDiagramsSkillActs[1].showFinish = false
        eightDiagramsSkillActs[2].showPrepare = false
        eightDiagramsSkillActs[2].showFinish = true
    elseif 3 == #eightDiagramsSkillActs then
        eightDiagramsSkillActs[1].showPrepare = true
        eightDiagramsSkillActs[1].showFinish = false
        eightDiagramsSkillActs[2].showPrepare = false
        eightDiagramsSkillActs[2].showFinish = false
        eightDiagramsSkillActs[3].showPrepare = false
        eightDiagramsSkillActs[3].showFinish = true
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    for _, act in pairs(eightDiagramsSkillActs) do
        funcChain:PushFunc(BattleCls.CPlayerBase.PlayChildActs_, self, {act})
    end
    funcChain:Run(callback)
end

return PlayerFengHouBaZhen