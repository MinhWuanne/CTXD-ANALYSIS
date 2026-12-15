local PlayerGuide = class("PlayerGuide", BattleCls.CPlayerBase)

function PlayerGuide:Run(act, srcAct)
    assert(iskindof(act, "ActGuide"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerGuide:DoRun_(srcAct)
    local function Dialogue(callback)
        if nil ~= self.act.dialogueId then
            local finishDialogueDelayCall = nil

            local function OnDialogueEnd(timeout)
                BattleScheduler.storyShowing = false
                if true == timeout then
                    StoryMgr.Close()
                else
                    DelayCallMgr.CancelDelayCall(finishDialogueDelayCall)
                end

--                BattleUI.panelBattleInfo.lblRoundIdx:SetTextStr("dialog over")
                if nil ~= callback then callback() end
            end

            finishDialogueDelayCall = DelayCallMgr.DelayCall(OnDialogueEnd, self.act.dialogueTime / BattleMgrCur.GetBattleRatio(), true)

--            BattleUI.panelBattleInfo.lblRoundIdx:SetTextStr(self.act.dialogueId)
        
            BattleScheduler.storyShowing = true
            if "BattleMgr" == PCore.GetCurMgrName() and nil == PageMgr.GetCurViewName() then
                StoryMgr.Show(self.act.dialogueId, OnDialogueEnd, true)
            else
                OnDialogueEnd()
            end
        
        else
            if nil ~= callback then callback() end
        end
    end

    local function Guide(callback)
        if  BattleConstants.GuideType.SKILL_BREAK == self.act.guideType or
            BattleConstants.GuideType.ULTIMATE_SKILL == self.act.guideType
        then
            local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
            
            if true == troopEntity:GetData().casting then
                if nil ~= callback then callback() end

            else
--                BattleUI.panelBattleInfo.lblRoundIdx:SetTextStr("guide")
                
                local autoGuideDelayCall = nil

                local function OnGuidedManual()
                    DelayCallMgr.CancelDelayCall(autoGuideDelayCall)
                end
            
                if "BattleMgr" == PCore.GetCurMgrName() and nil == PageMgr.GetCurViewName() then
                    GuideMgr.ShowBtlGuide("BTL_SKILL", function()
                        return BattleUI.UltSkillUI:GetGuideBtnForTroop(troopEntity)
                    end, OnGuidedManual)
                end

                local function AutoGuide()
                    GuideMgr.CheckClose()
                    BattleMgr.CastUltimateSkill(troopEntity:GetLoc())
                end

                autoGuideDelayCall = DelayCallMgr.DelayCall(AutoGuide, self.act.dialogueTime / BattleMgrCur.GetBattleRatio())

                local function OnUltimateSkillCasted()
                    troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_ENTER_ULTIMATE_SKILL_CASTING, OnUltimateSkillCasted)

--                    BattleUI.panelBattleInfo.lblRoundIdx:SetTextStr("guide over")
                    BattleScheduler.guiding = false

                    if nil ~= callback then callback() end
                end

                BattleScheduler.guiding = true
                troopEntity:AddEventListener(BattleConstants.EventType.TROOP_ENTER_ULTIMATE_SKILL_CASTING, OnUltimateSkillCasted)
            end
        
        else
            if nil ~= callback then callback() end
        end   
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(Dialogue)
    if not BattleScheduler.battle:IsReplay() then
        funcChain:PushFunc(Guide)
    end

    funcChain:Run(function()
        if not BattleScheduler.battle:IsReplay() then
            BattleMgr.ResumeServerBattle()
        end
        self:FinishAct_()
    end)

end

return PlayerGuide