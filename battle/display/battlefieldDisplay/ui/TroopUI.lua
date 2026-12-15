local TroopUI = class("TroopUI", BattleCls.CBattlefieldDisplay)

function TroopUI:Init(owner)
    assert(iskindof(owner, "EntityTroop"))

    self.owner = owner
    self.troop = owner:GetData()

    self.ui = wolf.UnitUIMgr:CreateUITemplate("battle_troop_ui")
    self.ui:NotReleaseByParent()
    self.ui:SetCreateRenderLayer(true)

    BattleCls.CBattlefieldDisplay.Init(self, self.ui, "troop ui")

    self.scalePerspectiveEnabled = false
    self.scaleInheritParent = false

    self.pnlName = wolf.UnitUIMgr:GetUINode(self.ui, "name")
    self.pnlName.lblName = wolf.UnitUIMgr:GetUINode(self.pnlName, "name")
    self.pnlName.imgBG = wolf.UnitUIMgr:GetUINode(self.pnlName, "bg")

    self.pnlInfo = wolf.UnitUIMgr:GetUINode(self.ui, "info")
    self.pnlInfo.pnlHP = wolf.UnitUIMgr:GetUINode(self.pnlInfo, "hp")
    self.pnlInfo.pnlHP.progress = wolf.UnitUIMgr:GetUINode(self.pnlInfo.pnlHP, "progress")
    self.pnlInfo.pnlHP.progress_reduce = wolf.UnitUIMgr:GetUINode(self.pnlInfo.pnlHP, "progress_reduce")

    self.pnlInfo.pnlSPSplit = wolf.UnitUIMgr:GetUINode(self.pnlInfo, "sp_progress_split")

    self.pnlInfo.pnlSP = wolf.UnitUIMgr:GetUINode(self.pnlInfo, "sp")
    self.pnlInfo.pnlSP.progress = wolf.UnitUIMgr:GetUINode(self.pnlInfo.pnlSP, "progress")

    self.spExternalEnabled = false

    self.pnlInfo.pnlSPExternal = wolf.UnitUIMgr:GetUINode(self.pnlInfo, "sp_external")
    self.pnlInfo.pnlSPExternal.progress = wolf.UnitUIMgr:GetUINode(self.pnlInfo.pnlSPExternal, "progress")

    self.buffCmds = {}
    self.buffIcons = {}
    self.buffCmdChanged = false

    self.pnlInfo.boxBuffs = wolf.UnitUIMgr:GetUINode(self.pnlInfo, "buffs")
    self.pnlInfo.boxBuffs:SetItemNum(0)
    self.pnlInfo.boxBuffs:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        local item = event:GetData_object()
        local index = item:GetIndex()
        local ui = item:GetUIControl()
        wolf.UnitUIMgr:GetUINode(ui, "img"):SetImageInfo(self.buffIcons[index + 1])
    end)

    self.pnlInfo:Hide()
    self.pnlName:Hide()

    self:UpdateUI()

    self.hideDelayCall = nil
end

function TroopUI:Dispose()
    self.pnlName = nil

    self.pnlInfo.pnlSP.progress:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
    self.pnlInfo.pnlSPExternal.progress:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
    self.pnlInfo = nil

    self.ui:LeaveParent()
    self.ui = nil

    self.spExternalEnabled = nil

    self.buffCmds = nil
    self.buffIcons = nil 
    self.buffCmdChanged = nil

    if nil ~= self.hideDelayCall then
        DelayCallMgr.CancelDelayCall(self.hideDelayCall)
        self.hideDelayCall = nil
    end

    self.owner = nil

    BattleCls.CBattlefieldDisplay.Dispose(self)
end

function TroopUI:Update(delta)
    if self.buffCmdChanged then
        self.buffIcons = {}
        local icon
        for cmd, num in pairs(self.buffCmds) do
            if num > 0 then
                icon = BuffEffectTable.buff[cmd].icon
                if nil ~= icon then
                    if BuffEffectTable.buff[cmd].stackIcon then
                        for i = 1, num do
                            table.insert(self.buffIcons, icon)
                        end
                    else
                        table.insert(self.buffIcons, icon)
                    end
                end
            end
        end

        self.pnlInfo.boxBuffs:SetItemNum(#self.buffIcons)
        self.pnlInfo.boxBuffs:SetLocalPos(cc.p(3, -35 + 35 * (math.ceil(#self.buffIcons / 3) - 1)))

        self.buffCmdChanged = false
    end

    BattleCls.CBattlefieldDisplay.Update(self, delta)
end

function TroopUI:GetUIControl()
    return self.ui
end

function TroopUI:SetAlpha(alpha)
    self.ui:SetLocalAlpha(alpha)
end

-------------------------------------------------------------------------

function TroopUI:ShowName()
    if nil ~= self.hideDelayCall then
        DelayCallMgr.CancelDelayCall(self.hideDelayCall)
        self.hideDelayCall = nil
    end

    self.pnlName:PlayShow()

    if not self.troop.isBossTroop then
        self.pnlInfo:PlayHide()
    end
    self.ui:PlayShow()
end

function TroopUI:ShowDetail()
    if nil ~= self.hideDelayCall then
        DelayCallMgr.CancelDelayCall(self.hideDelayCall)
        self.hideDelayCall = nil
    end

    self.pnlInfo:PlayShow()
    self.pnlName:PlayHide()

    self.ui:PlayShow()
end

function TroopUI:Hide(delay)
    if self.troop.isBossTroop then
        return
    end

    if nil ~= self.hideDelayCall then
        DelayCallMgr.CancelDelayCall(self.hideDelayCall)
        self.hideDelayCall = nil
    end

    if delay and delay > 0 then
        self.hideDelayCall = DelayCallMgr.DelayCall(function()
            self.hideDelayCall = nil
            self.ui:PlayHide()
        end, delay)
    else
        self.ui:PlayHide()
    end
end

function TroopUI:IsShow()
    return self.ui:IsVisible()
end

-------------------------------------------------------------------------

function TroopUI:UpdateUI()
    self.pnlName.lblName:SetTextTemplate("new_" .. Utils.GetColorByAptitude(self.troop.aptitude) .. "_zhandou")
    self.pnlName.lblName:SetTextStr(self.troop.heroName)

    self.pnlName.imgBG:SetImageInfo("zhandou_wujiang_name_bg_" .. Utils.GetColorByAptitude(self.troop.aptitude))

    if not self.troop.isChariot then
        self.pnlInfo.pnlHP:Show()
        -- self.pnlInfo.pnlHP.progress:SetMaxNum(self.troop.hpMax)
        -- self.pnlInfo.pnlHP.progress:SetCurNum(self.troop.hp, true)
        self:UpdateHpProgress(self.troop.hpMax,self.troop.hp,false)
    elseif not self.troop.isBossTroop then
        self.pnlInfo.pnlHP:Hide()
    end

    if not self.troop.isSoldierTroop then
        self.pnlInfo.pnlSP:Show()
        self.pnlInfo.pnlSPExternal:Show()
        self.pnlInfo.pnlSPSplit:Show()

        self.pnlInfo.pnlSP.progress:SetMaxNum(BattleConstants.SP_TROOP_BASIC_MAX)
        self.pnlInfo.pnlSP.progress:SetCurNum(self.troop.sp, true) 
    
    elseif not self.troop.isBossTroop then
        self.pnlInfo.pnlSP:Hide()
        self.pnlInfo.pnlSPExternal:Hide()
        self.pnlInfo.pnlSPSplit:Hide()
    end

    self.spExternalEnabled = (not self.troop.isSoldierTroop) and (self.troop.spMax - BattleConstants.SP_TROOP_BASIC_MAX > 0)
    if self.spExternalEnabled then
        self.pnlInfo.pnlSPExternal:Show()
        self.pnlInfo.pnlSPExternal.progress:SetMaxNum(BattleConstants.SP_TROOP_BASIC_MAX)
        self.pnlInfo.pnlSPExternal.progress:SetCurNum(self.troop.sp - BattleConstants.SP_TROOP_BASIC_MAX, true)
    else
        self.pnlInfo.pnlSPExternal:Hide()
    end
    
    self.minHP = self.troop.hpMax * 0
end

function TroopUI:UpdateSP(autoHide)
    if self.troop.isSoldierTroop then return end

    self:ShowDetail()

    if self.spExternalEnabled then
        self.pnlInfo.pnlSP.progress:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
        self.pnlInfo.pnlSPExternal.progress:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)

        local spPre = self.pnlInfo.pnlSP.progress:GetCurNum() + self.pnlInfo.pnlSPExternal.progress:GetCurNum()

        if self.troop.sp > spPre then
            self.pnlInfo.pnlSP.progress:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function()
                self.pnlInfo.pnlSP.progress:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
                self.pnlInfo.pnlSPExternal.progress:SetCurNum(self.troop.sp - BattleConstants.SP_TROOP_BASIC_MAX, false)
            end)
            self.pnlInfo.pnlSP.progress:SetCurNum(self.troop.sp, false)
        else
            self.pnlInfo.pnlSPExternal.progress:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function()
                self.pnlInfo.pnlSPExternal.progress:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
                self.pnlInfo.pnlSP.progress:SetCurNum(self.troop.sp, false)
            end)
            self.pnlInfo.pnlSPExternal.progress:SetCurNum(self.troop.sp - BattleConstants.SP_TROOP_BASIC_MAX, false)
        end
    
    else
        self.pnlInfo.pnlSP.progress:SetCurNum(self.troop.sp, false)
    end

    if autoHide then
        self:Hide(1.5)
    end
end

function TroopUI:UpdateHurt(autoHide)
    self:ShowDetail()

    if self.troop.hp > 0 and self.troop.hp < self.minHP then
        -- self.pnlInfo.pnlHP.progress:SetCurNum(self.minHP, false)
        self:UpdateHpProgress(nil,self.minHP,true)
    else
        -- self.pnlInfo.pnlHP.progress:SetCurNum(self.troop.hp, false)
        self:UpdateHpProgress(nil,self.troop.hp,true)
    end

    if autoHide then
        self:Hide(1.5)
    end
end

function TroopUI:UpdateRecover(autoHide)
    self:ShowDetail()

    -- self.pnlInfo.pnlHP.progress:SetCurNum(self.troop.hp, false)
    self:UpdateHpProgress(nil,self.troop.hp,true)
    if autoHide then
        self:Hide(1.5)
    end
end

function TroopUI:UpdateHPMax(autoHide)
    self:ShowDetail()

    local val = self.pnlInfo.pnlHP.progress:GetCurNum()
    -- self.pnlInfo.pnlHP.progress:SetMaxNum(self.troop.hpMax)
    -- self.pnlInfo.pnlHP.progress:SetCurNum(val, true)
    -- self.pnlInfo.pnlHP.progress:SetCurNum(self.troop.hp, false)
    self:UpdateHpProgress(self.troop.hpMax,val,false)
    self:UpdateHpProgress(nil,self.troop.hp,true)
    if autoHide then
        self:Hide(1.5)
    end
end

function TroopUI:UpdateHpProgress( max,cur,play )
    self.pnlInfo.pnlHP.progress:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
    if max then
        self.pnlInfo.pnlHP.progress:SetMaxNum(max)
        self.pnlInfo.pnlHP.progress_reduce:SetMaxNum(max)
    end


    if play then
        self.pnlInfo.pnlHP.progress:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End,function ( ... )
            self.pnlInfo.pnlHP.progress_reduce:SetCurNum(cur)
        end)
    else
        self.pnlInfo.pnlHP.progress_reduce:SetCurNum(cur,true)
    end
    self.pnlInfo.pnlHP.progress:SetCurNum(cur,not play)
end

function TroopUI:ShowUltimateSkillCasting()
end

function TroopUI:HideUltimateSkillCasting()
end

function TroopUI:AddBuffCmd(buffCmd)
    local cmd = buffCmd.status or buffCmd.attr or buffCmd.linking

    if nil == self.buffCmds[cmd] then self.buffCmds[cmd] = 0 end
    self.buffCmds[cmd] = self.buffCmds[cmd] + 1

    self.buffCmdChanged = true
end

function TroopUI:RemoveBuffCmd(buffCmd)
    local cmd = buffCmd.status or buffCmd.attr or buffCmd.linking
    
    self.buffCmds[cmd] = self.buffCmds[cmd] - 1

    self.buffCmdChanged = true
end

return TroopUI