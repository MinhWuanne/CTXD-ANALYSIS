local PlayerHuFengHuanYu = class("PlayerHuFengHuanYu", BattleCls.CPlayerCommonSkill)

function PlayerHuFengHuanYu:DoRun_()
    self.changeSpace = not BattleScheduler.battle:IsMacro()

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerHuFengHuanYu:OnInfoEvent_(eventName, params, callback)
    if "CHANGE_SPACE" == eventName then
        if self.changeSpace then
            self:ChangeSpace_(callback)
        elseif nil ~= callback then
            callback()
        end
    elseif "CAST_EIGHT_DIAGRAMS_SKILL" == eventName then
        self:CastEightDiagramsSkill_(callback)
        
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerHuFengHuanYu:ChangeSpace_(callback)
    local layout = wolf.UnitUIMgr:CreateUITemplate("battle_skill_hu_feng_huan_yu_space")
    BattleMgrCur.layout:AddChild(layout)
    layout:SetCreateRenderLayer(true)
    layout:SetRenderLayer(999)

    local function PlayHero()
        local action = display.newAction()
        layout:AddChild(action)
        action:SetFileInfo(self.hero.actionPath .. self.hero.actionFileName .. ".action")
        action:SetAction(BattleConstants.AvatarActionType.SKILL .. "_" .. self.hero.dir)
        action:SetWorldPos(BattleStage.PosPerspectiveToScreen(BattleStage.CalcPosPerspective(self.hero:GetAvatarNode():GetWorldPosSandbox(), self.hero:GetAvatarNode():GetWorldHeight())))
        action:SetLocalScale(BattleStage.ScalePerspectiveToScreen(BattleStage.CalcScalePerspective(self.hero:GetAvatarNode():GetWorldPosSandbox(), self.hero:GetAvatarNode():GetWorldHeight())).x
            * self.hero:GetAvatarNode():GetWorldScaleSandbox().x / action:GetParent():GetWorldScale().x)
        action:Play()

        if nil ~= callback then callback() end
    end

    local function RemoveLayout()
        layout:LeaveParent()
        layout:UnActive()
        layout = nil
    end

    DoAction.RunAction(layout, DoActionConfig.battleHuFengHuanYu, false, {RemoveLayout, PlayHero})
end

function PlayerHuFengHuanYu:CastEightDiagramsSkill_(callback)
    local function IsEvolveAct(act)
        if  (BattleConstants.ActType.ADD_BUFF == act.type or BattleConstants.ActType.REMOVE_BUFF == act.type) and
            act.srcTroop == self.act.srcTroop and not act.started
        then
            if BattleConstants.ActType.ADD_BUFF == act.type then
                local eightDiagramsSkillAct
                for _, buffCmd in pairs(act.buff.buffCmds) do
                    if BattleConstants.BuffCmdType.STATUS == buffCmd.type and BattleConstants.BuffCmdStatusType.EVOLVATION == buffCmd.status then
                        assert(nil == eightDiagramsSkillAct)
                        local acts = act:SearchActChildren(function(act)
                            return BattleConstants.ActType.EIGHT_DIAGRAMS == act.type
                        end)
                        assert(1 == #acts)
                        eightDiagramsSkillAct = acts[1]
                        eightDiagramsSkillAct.showPrepare = false
                        eightDiagramsSkillAct.showFinish = false

                        local function OnEightDiagramsSkillOver()
                            eightDiagramsSkillAct:RemoveEventListener(BattleConstants.EventType.ACT_FINISHED, OnEightDiagramsSkillOver)
                            if nil ~= callback then callback() end
                        end
                        eightDiagramsSkillAct:AddEventListener(BattleConstants.EventType.ACT_FINISHED, OnEightDiagramsSkillOver)
                        
                        return true
                    end
                end

            elseif BattleConstants.ActType.REMOVE_BUFF == act.type then
                for _, buffCmd in pairs(self.troopEntity:GetData():GetBuff(act.uId).buffCmds) do
                    if BattleConstants.BuffCmdType.STATUS == buffCmd.type and BattleConstants.BuffCmdStatusType.EVOLVATION == buffCmd.status then
                        return true
                    end
                end
            end
        end

        return false
    end

    self:PlayChildActs_(self.act:SearchActChildren(IsEvolveAct))
end 

return PlayerHuFengHuanYu