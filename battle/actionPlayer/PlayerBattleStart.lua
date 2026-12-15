local PlayerBattleStart = class("PlayerBattleStart", BattleCls.CPlayerBase)

function PlayerBattleStart:Run(act)
    assert(iskindof(act, "ActBattleStart"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerBattleStart:CreateTroopAndSetUI_(callback)
    if not BattleHelper.IsMacroBattleType(BattleScheduler.battle.type) then
        BattleUI.UpdateBattleInfo()
    end

    BattleUI.UpdateBattleBuffs()

    if not BattleHelper.IsMacroBattleType(BattleScheduler.battle.type) then
        BattleUI.UpdateAutoState()
        BattleUI.UpdateRatioMagnificationState()
        BattleUI.UpdateBackState()
        BattleUI.UpdateSectionScoreState()
    else
        BattleUI.UpdateAutoStateMacro()
        BattleUI.UpdateKillNums()
    end

    if BattleConstants.BattleType.WorldDuel == BattleScheduler.battle.type and ValueModify.GetValue(ValueModify.type.player_lv) <= UnLockMgr.FTIP_LEVEL then
        BattleUI.ShowDuelTip()
    end

    if self.act.showTroopsEnter and BattleScheduler.battle:ShouldShowGroundMark() then
        local groundSidesMark = BattleCls.CGroundSidesMarkUI.new()
        groundSidesMark:Init()
        BattleStage.AddBGMark(groundSidesMark)
        groundSidesMark:SetPosSandbox(cc.p(0, 0))

        self.act:AddEventListener(BattleConstants.EventType.ACT_FINISHED, function()
            groundSidesMark:Hide(function()
                BattleStage.RemoveBGMark(groundSidesMark, true)
            end)
        end)
    end

    BattleMgrCur.GetTroopMgr():CreateAllTroops(self.act.showTroopsEnter, function()
        BattleMgrCur.GetTroopMgr():InitFightingTroopsData(BattleConstants.Side.ATT)
        BattleMgrCur.GetTroopMgr():InitFightingTroopsData(BattleConstants.Side.DEF)

        BattleUI.UpdatePlayerInfo(BattleConstants.Side.ATT)
        BattleUI.UpdatePlayerInfo(BattleConstants.Side.DEF)
        
        if nil ~= callback then callback() end
    end)
end

function PlayerBattleStart:CheckCreateBattle_()
    if nil ~= self.act.battle then
        BattleScheduler.battle = self.act.battle
        BattleScheduler.battle.sectionIdx = BattleScheduler.battle.sectionIdx + 1
    end
end

function PlayerBattleStart:SetBattleQueue_()
    if BattleConstants.BattleType.Story ~= BattleScheduler.battle.type then
        BattleUI.UpdateQueueNum(BattleConstants.Side.ATT)
        BattleUI.UpdateQueueNum(BattleConstants.Side.DEF)

        if BattleScheduler.battle:ControlBattleQueue() then
            BattleMgr.GetBattleQueue(BattleConstants.Side.ATT, 1)
            BattleMgr.GetBattleQueue(BattleConstants.Side.DEF, 1)
        end

    else
        BattleUI.DisableBattleQueueBtn()
    end
end

function PlayerBattleStart:EnterTroopsWithDialogs_(callback)
    local allDialogues = {}
    for _, dialogue in pairs(BattleScheduler.battle.dialogues or {}) do
        local i = string.find(dialogue["dialogueType"], "_")
        if nil ~= i then
            dialogue["dialogueType"] = string.sub(dialogue["dialogueType"], 1, i - 1)
        end

        if nil == allDialogues[dialogue["dialogueType"]] then
            allDialogues[dialogue["dialogueType"]] = {}
        end
        table.insert(allDialogues[dialogue["dialogueType"]], dialogue)
    end

    local function Dialogue(dialogueType, callback)
        local funcChain = FuncChainMgr.GetFuncChain()
        for _, dialogue in pairs(allDialogues[dialogueType] or {}) do
            funcChain:PushFunc(function(callback)
                local finishDialogueDelayCall = nil

                local function OnDialogueEnd(timeout)
                    BattleScheduler.storyShowing = false
                    if true == timeout then
                        StoryMgr.Close()
                    else
                        DelayCallMgr.CancelDelayCall(finishDialogueDelayCall)
                    end
                    if nil ~= callback then callback() end
                end

                finishDialogueDelayCall = DelayCallMgr.DelayCall(OnDialogueEnd, dialogue["dialogueTime"] / 1000 / BattleMgrCur.GetBattleRatio(), true)
                
                BattleScheduler.storyShowing = true
                if "BattleMgr" == PCore.GetCurMgrName() and nil == PageMgr.GetCurViewName() then
                    StoryMgr.Show(dialogue["dialogueId"], OnDialogueEnd)
                else
                    OnDialogueEnd()
                end
            end)
        end
        funcChain:Run(callback) 
    end

    local function IsMine(troop)
        return (BattleConstants.Side.ATT == BattleConfig.GetSide(troop.loc) and not troop.isHelperTroop and not troop.isChariot)
    end

    local function IsHelper(troop)
        return (BattleConstants.Side.ATT == BattleConfig.GetSide(troop.loc) and troop.isHelperTroop and not troop.isChariot)
    end

    local function IsChariot(troop)
        return (BattleConstants.Side.ATT == BattleConfig.GetSide(troop.loc) and not troop.isHelperTroop and troop.isChariot)
    end

    local function IsEnemy(troop)
        return BattleConstants.Side.DEF == BattleConfig.GetSide(troop.loc)
    end

    local function RunTroopsEnter(troopFilterFunc, callback)
        local troops = {}
        local enterFinishedNum = 0
            
        local function OnTroopEnterFinished()
            enterFinishedNum = enterFinishedNum + 1
            if enterFinishedNum == #troops then
                if nil ~= callback then callback() end
            end
        end

        local rows = {}
        local row
        for _, troopEntity in pairs(BattleMgrCur.GetTroopMgr():GetAllTroopEntities()) do
            local enter = troopFilterFunc(troopEntity:GetData())
            if true == enter then
                table.insert(troops, troopEntity)
                row = BattleConfig.GetRow(troopEntity:GetLoc())
                if false == table.indexof(rows, row) then
                    table.insert(rows, row)
                end
            end
        end

        if #troops > 0 then
            for _, troopEntity in pairs(troops) do
                if #rows > 1 then
                    DelayCallMgr.DelayCall(function()
                        troopEntity:EnterBattlefield(OnTroopEnterFinished)
                    end, BattleConfig.GetTroopEnterDelay(troopEntity:GetLoc()))
                else
                    troopEntity:EnterBattlefield(OnTroopEnterFinished)
                end
            end
        else
            if nil ~= callback then callback() end
        end
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    if BattleScheduler.battle:HasStory() then
        funcChain:PushFunc(Dialogue, BattleConstants.DialogueTpye.EnemyBefore)
        if nil == allDialogues[BattleConstants.DialogueTpye.EnemyfAfter] then
            funcChain:PushFuncsCallbackLast(
                {RunTroopsEnter, IsMine},
                {RunTroopsEnter, IsEnemy},
                {BattleStage.UnFocusCamera, 1}
            )
        else
            funcChain:PushFunc(Dialogue, BattleConstants.DialogueTpye.EnemyfAfter)
            funcChain:PushFunc(RunTroopsEnter, IsMine)
        end
        funcChain:PushFunc(Dialogue, BattleConstants.DialogueTpye.HelperBefore)
        funcChain:PushFunc(RunTroopsEnter, IsHelper)
        funcChain:PushFunc(Dialogue, BattleConstants.DialogueTpye.HelperAfter)
        funcChain:PushFunc(RunTroopsEnter, IsChariot)
        funcChain:PushFunc(Dialogue, BattleConstants.DialogueTpye.BattleBefore)

    else
        funcChain:PushFuncsCallbackLast(
            {RunTroopsEnter, function() return true end},
            {BattleStage.UnFocusCamera, 1}
        )
    end

    funcChain:Run(callback)
end

function PlayerBattleStart:DoRun_()
    self:CheckCreateBattle_()

    self:SetBattleQueue_()

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(function(callback)
        self:CreateTroopAndSetUI_(callback)
    end)

    if self.act.showTroopsEnter then
        funcChain:PushFunc(function(callback)
            self:EnterTroopsWithDialogs_(callback)
        end)
    
        funcChain:PushFunc(BattleUI.PlayBattleStart)
        funcChain:PushDelay(0.3)
    
    else
        funcChain:PushFunc(function(callback)
            BattleUI.ShowPlayersInfo()
            if nil ~= callback then callback() end
        end)
    end

    funcChain:Run(function() self:Finish_() end)
end

function PlayerBattleStart:Finish_()
    local enable, side = BattleScheduler.battle:ControlUltimateSkill()
    if enable then
        BattleUI.UltSkillUI:Start(side)
    end

    if BattleScheduler.battle:NeedResumeWhenStart() then
        BattleMgr.ResumeServerBattle()
    end

    self:FinishAct_()
end

return PlayerBattleStart