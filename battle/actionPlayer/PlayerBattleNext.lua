local PlayerBattleNext = class("PlayerBattleNext", BattleCls.CPlayerBase)

function PlayerBattleNext:Run(act)
    assert(iskindof(act, "ActBattleNext"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerBattleNext:DoRun_()
    local function RemoveChariots()
        local loc
        for _, troopEntity in pairs(BattleMgrCur.troopMgr:GetAllTroopEntities()) do
            if troopEntity:GetSide() == self.act.side and troopEntity:GetData().isChariot then
                loc = troopEntity:GetLoc()
                
                troopEntity:Die(0, false, 0, nil, nil, {}, true)

                BattleMgrCur.troopMgr:DisposeTroopEntity(loc)
                BattleScheduler.battle:RemoveTroop(loc)
            end  
        end
    end

    local function PrepareData()
        BattleScheduler.battle.sidesInfo[self.act.side].name = self.act.name
        BattleScheduler.battle.sidesInfo[self.act.side].hpMax = self.act.hpMax
        BattleScheduler.battle.sidesInfo[self.act.side].forceId = self.act.forceId
        BattleScheduler.battle.sidesInfo[self.act.side].uniqueId = self.act.uniqueId
        BattleScheduler.battle.sidesInfo[self.act.side].armyId = self.act.armyId
        BattleScheduler.battle.sidesInfo[self.act.side].playerLv = self.act.playerLv
        BattleScheduler.battle.sidesInfo[self.act.side].fightPower = self.act.fightPower
        BattleScheduler.battle.sidesInfo[self.act.side].playerPic = self.act.playerPic
        BattleScheduler.battle.sidesInfo[self.act.side].chiefHeroName = self.act.chiefHeroName
        BattleScheduler.battle.sidesInfo[self.act.side].isDuplicate = self.act.isDuplicate
        BattleScheduler.battle.sidesInfo[self.act.side].preAttacker = BattleConstants.TROOP_LOC_NONE

        BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].killNum = self.act.killNum[BattleConstants.Side.ATT]
        BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].killNum = self.act.killNum[BattleConstants.Side.DEF]

        BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].battleBuffs = self.act.battleBuffs[BattleConstants.Side.ATT]
        BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].battleBuffs = self.act.battleBuffs[BattleConstants.Side.DEF]

        for _, troop in pairs(self.act.troops) do
            BattleScheduler.battle:AddTroop(troop)
        end
    end

    ----------------------------------------------------------------------------------

    local function CreateTroopEntities(callback)
        local funcChain = FuncChainMgr.GetFuncChain()

        local troopEntity
        for _, troop in pairs(self.act.troops) do
            funcChain:PushFunc(function(callback)
                troopEntity = BattleMgrCur.GetTroopMgr():CreateTroopEntity(troop)
                troopEntity:WaitEnterBattlefield()
                DelayCallMgr.DelayCall(callback, DelayCallMgr.NEXT_FRAME)
            end)
        end


        funcChain:Run(function()
            BattleMgrCur.GetTroopMgr():InitFightingTroopsData(self.act.side)
            
            if nil ~= callback then callback() end
        end)
    end

    ----------------------------------------------------------------------------------

    local allDialogues = {}
    for _, dialogue in pairs(self.act.dialogues or {}) do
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

    local function IsNewBattleSide(troop)
        return BattleConfig.GetSide(troop.loc) == self.act.side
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

    ----------------------------------------------------------------------------------

    if BattleUI.UltSkillUI:IsStarted() then
        BattleUI.UltSkillUI:Over()
    end

    RemoveChariots()

    PrepareData()

    BattleUI.UpdateBattleBuffs()

    if BattleHelper.IsMacroBattleType(BattleScheduler.battle.type) then
        BattleUI.UpdateKillNums()
    end

    if BattleScheduler.battle:ControlBattleQueue() then
        BattleScheduler.ShiftBattleQueueForReplay(self.act.side)
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFuncsCallbackLast(
        {BattleUI.PlayBattleNext, self.act.side},
        {CreateTroopEntities})

    funcChain:PushFunc(function(callback)
        BattleUI.UpdatePlayerInfo(self.act.side)
        if nil ~= callback then callback() end
    end)

    if BattleScheduler.battle:HasStory() then
        if BattleConstants.Side.DEF == self.act.side then
            funcChain:PushFunc(Dialogue, BattleConstants.DialogueTpye.EnemyBefore)
            funcChain:PushFunc(RunTroopsEnter, IsEnemy)
            funcChain:PushFunc(Dialogue, BattleConstants.DialogueTpye.EnemyfAfter)
            
        elseif BattleConstants.Side.ATT == self.act.side then
            funcChain:PushFunc(RunTroopsEnter, IsMine)
            funcChain:PushFunc(Dialogue, BattleConstants.DialogueTpye.HelperBefore)
            funcChain:PushFunc(RunTroopsEnter, IsHelper)
            funcChain:PushFunc(Dialogue, BattleConstants.DialogueTpye.HelperAfter)
            funcChain:PushFunc(RunTroopsEnter, IsChariot)
        end
    
    else
        funcChain:PushFunc(RunTroopsEnter, IsNewBattleSide)
    end

    funcChain:PushDelay(0.3)
    funcChain:Run(function()
        local enable, side = BattleScheduler.battle:ControlUltimateSkill()
        if enable then
            BattleUI.UltSkillUI:Start(side)
        end

        if not BattleScheduler.battle:IsReplay() then
            if nil ~= self.act.dialogues and #self.act.dialogues > 0 then
                BattleMgr.ResumeServerBattle()
            end
        end

        self:FinishAct_()
    end)
end

return PlayerBattleNext