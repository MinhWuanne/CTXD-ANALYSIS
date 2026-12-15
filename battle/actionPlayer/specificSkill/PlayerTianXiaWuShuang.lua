local PlayerTianXiaWuShuang = class("PlayerTianXiaWuShuang", BattleCls.CPlayerCommonSkill)

function PlayerTianXiaWuShuang:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false
    self.autoRunBuffFriendsBySkillInfo = false

    self.showText = not BattleScheduler.battle:IsMacro() and ProductLine.UseMainland

    if self.showText then
        self.skillInfo.release.minDuration = 4.8
    else
        self.skillInfo.release.minDuration = 3.8
    end

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerTianXiaWuShuang:InitStepConditions_()
    BattleCls.CPlayerCommonSkill.InitStepConditions_(self)

    self.stepConditions["fade_out_over"] = false
    self.stepConditions["transfer_over"] = false
    self.stepConditions["move_skill_over"] = false
end

function PlayerTianXiaWuShuang:OnSkillReleasing_(event)
    local eventName = event:GetData_object():GetEventName()

    if "FADE_OUT" == eventName then
        self:HeroFadeOut_(function()
            self.stepConditions["fade_out_over"] = true
        end)
    
    elseif "TRANSFER" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            self:HeroTransfer_(function()
                self.stepConditions["transfer_over"] = true
            end)
        end, {"fade_out_over"})

    elseif "MOVE_SKILL" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            self:HeroMoveSkill_(function()
                self.stepConditions["move_skill_over"] = true
            end)
        end, {"transfer_over"})

    else
        BattleCls.CPlayerCommonSkill.OnSkillReleasing_(event, self)
    end
end

function PlayerTianXiaWuShuang:OnInfoEvent_(eventName, params, callback)
    if "SHOW_TEXT" == eventName then
        if self.showText then
            self:ShowText_(callback)
        elseif nil ~= callback then
            callback()
        end
    
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerTianXiaWuShuang:HeroFadeOut_(callback)
    self.hero:FadeOut(0.1, callback)
end

function PlayerTianXiaWuShuang:HeroTransfer_(callback)
    BattleStage.RemoveNodeFromUnitLayer(self.hero, false)
    BattleStage.AddNodeToSky(self.hero, true)

    self.hero:SetPosSandbox(BattleHelper.GetPosByConfig(self.skillInfo.transferToPos, self.side))
    self.hero:SetScaleSandbox(cc.pMul(self.hero:GetScaleSandbox(), 1.5))

    self.hero:FadeIn(0.1, callback)
end

function PlayerTianXiaWuShuang:HeroMoveSkill_(callback)
    self:RunHitEnemiesBySkillInfo_()

    self.hero:PlayEffectsByConfig(self.skillInfo.attackEffect, self.side, BattleConstants.TROOP_LOC_NONE, function(eventName, params, callback)
        self:OnInfoEvent_(eventName, params, callback)
    end)
    self.hero:PlayMove(BattleHelper.GetPosByConfig(self.skillInfo.runToPos, self.side), 1.8, nil, nil, true, true, function()
        self:HeroGoBack_()
        self:RunBuffFriendsBySkillInfo_()
        if nil ~= callback then callback() end
    end)
end

function PlayerTianXiaWuShuang:HeroGoBack_()
    if not self.showText then
        self.hero:PlayEffectsByConfig(self.skillInfo.goBackEffect, self.side)
    end

    BattleStage.RemoveNodeFromSky(self.hero, false)
    BattleStage.AddNodeToUnitLayer(self.hero, true)

    self.hero:SetPosSandbox(self.troopDisplay:GetAvatarPosInFormation(self.hero))
    self.hero:SetScaleSandbox(cc.pMul(self.hero:GetScaleSandbox(), 1 / 1.5))

    if not self.showText then
        self.hero:PlayEffectsByConfig(self.skillInfo.goBackEffect, self.side)
    end
end

function PlayerTianXiaWuShuang:ShowText_(callback)
    local layout = wolf.UnitUIMgr:CreateUITemplate("battle_skill_tian_xia_wu_shuang_text")
    BattleMgrCur.layout:AddChild(layout)
    layout:SetCreateRenderLayer(true)
    layout:SetRenderLayer(999)

    local text = wolf.UnitUIMgr:GetUINode(layout, "matte/text"):GetImage():GetDragonBones()
    text:SetLocalColor(cc.c4b(255, 0, 0, 255))
    text:AddEventLua(Evt.Evt_Core_DB_COMPLETE, function()
        layout:AddEventLua(Evt.Evt_Core_UI_Hide_Over, function()
            layout:LeaveParent()
            layout:UnActive()
            layout = nil
        end)
        layout:PlayHide()
    end)
    text:Play()
end

return PlayerTianXiaWuShuang
