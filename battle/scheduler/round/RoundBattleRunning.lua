local RoundBattleRunning = class("RoundBattleRunning", BattleCls.CRoundBase)

function RoundBattleRunning:Init(data, idx)
    BattleCls.CRoundBase.Init(self, data, idx)

    local data = data["roundCmd"]

    self.battleId = data["battleId"]
    self.roundNo = data["round"]
    self.side = data["side"]

    local actRoot = nil
    for i, actRootData in ipairs(data["actions"]) do
        actRoot = ActFactory.CreateAct(actRootData, self.idx, nil)
        assert(nil ~= actRoot)
        table.insert(self.actTrees, actRoot)
    end
    
    local function GenActGroupForChildren(act)
        if nil == next(act.childActs) then return end

        local actGroup = BattleCls.CActGroup.new()
        actGroup:Init(self.idx)
        for _, actChild in pairs(act.childActs) do
            actGroup:AddAct(actChild)
        end

        table.insert(self.actGroups, actGroup)

        for _, actChild in pairs(act.childActs) do
            GenActGroupForChildren(actChild)
        end
    end

    for i, actRoot in pairs(self.actTrees) do
        local actGroup = BattleCls.CActGroup.new()
        actGroup:Init(self.idx)
        actGroup:AddAct(actRoot)
        actGroup._isRoot = true
        table.insert(self.actGroups, actGroup)
        GenActGroupForChildren(actRoot)
    end

    for groupIdx, actGroup in ipairs(self.actGroups) do
        actGroup.idx = groupIdx
        
        for idx, act in ipairs(actGroup.acts) do
            act.idx = idx
            act.groupIdx = groupIdx
        end
    end
end

function RoundBattleRunning:Start()
    BattleCls.CRoundBase.Start(self)

    BattleUI.UpdateRoundIdx(self.roundNo)
end

function RoundBattleRunning:StartNextActGroup_()
    local allActGroupFinished = true
    for _, actGroup in pairs(self.actGroups) do
        if false == actGroup.started then
            self.actGroupCur = actGroup

            if self.actGroupCur._isRoot then
                BattleMgrCur.GetTroopMgr():UpdeteTroopsOfLocChanged()

                for _, act in pairs(self.actGroupCur.acts[1]:SearchActTree(function(act)
                    return BattleConstants.ActType.SHIFT_LOC == act.type
                end)) do
                    BattleMgrCur.GetTroopMgr():PreChangeTroopLoc(act.srcTroop, act.newLoc)
                end
            end
            self.actGroupCur:Start()

            allActGroupFinished = false
            break
        
        else
            if false == actGroup.finished then
                allActGroupFinished = false
            end
        end
    end

    if true == allActGroupFinished then
        BattleMgrCur.GetTroopMgr():UpdeteTroopsOfLocChanged()

        BattleMgrCur.GetTroopMgr():ClearDeadTroops()

        self:FinishRound_()
    end
end

return RoundBattleRunning