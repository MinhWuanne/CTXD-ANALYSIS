local PlayerSectionNext = class("PlayerSectionNext", BattleCls.CPlayerSectionStart)

function PlayerSectionNext:Run(act)
    assert(iskindof(act, "ActSectionNext"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerSectionNext:DoRun_(callback)
    if BattleUI.UltSkillUI:IsStarted() then
        BattleUI.UltSkillUI:Over()
    end

    local function PlaySectionEnd(callback)
        BattleScheduler.battle.attScore = self.act.battle.attScore
        BattleScheduler.battle.defScore = self.act.battle.defScore

        BattleUI.PlaySectionEnd(callback)
    end

    local function SetBattleDataAndRecreateTroops(callback)
        for _, troopEntity in pairs(BattleMgrCur.GetTroopMgr():GetAllTroopEntities()) do
            troopEntity:GetData().dead = true
        end
        local troopLocsDied = BattleMgrCur.GetTroopMgr():ClearDeadTroops()
        for _, loc in pairs(troopLocsDied) do
             BattleScheduler.battle:RemoveTroop(loc)
        end

        BattleScheduler.battle = self.act.battle
        BattleScheduler.battle.sectionIdx = BattleScheduler.battle.sectionIdx + 1

        self:SetBattleQueue_()

        self:CreateTroopAndSetUI_(callback)
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(PlaySectionEnd)
    funcChain:PushFunc(SetBattleDataAndRecreateTroops)

    funcChain:PushFunc(function(callback) self:EnterTroopsWithDialogs_(callback) end)
    funcChain:PushFunc(BattleUI.PlaySectionStart)

    funcChain:PushFunc(function(callback)
        if nil == next(BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].troops) then
            self:RunSectionBye_(BattleConstants.Side.ATT, callback)
        elseif nil == next(BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].troops) then
            self:RunSectionBye_(BattleConstants.Side.DEF, callback)
        elseif nil ~= callback then
            DelayCallMgr.DelayCall(callback, 0.3)
        end
    end)

    funcChain:Run(function()
        self:Finish_()
        if nil ~= callback then callback() end
    end)
end

function PlayerSectionNext:Finish_()
    if  #BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].troops > 0 and
        #BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].troops > 0
    then
        local enable, side = BattleScheduler.battle:ControlUltimateSkill()
        if enable then
            BattleUI.UltSkillUI:Start(side)
        end
    end

    if not BattleScheduler.battle:IsReplay() then
        if nil ~= self.act.dialogues and #self.act.dialogues > 0 then
            BattleMgr.ResumeServerBattle()
        end
    end

    self:FinishAct_()
end

return PlayerSectionNext